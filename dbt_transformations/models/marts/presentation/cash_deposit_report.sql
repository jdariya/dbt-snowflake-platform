{{ config(
    alias='cash_deposit_report'
) }}

WITH raw AS (
  SELECT
    p.ledger_item_guid                                                     AS pmtguid,
    MAX(p.patient_code)                                                    AS patnum,
    MAX(pat.status_code)                                                   AS patstatus,
    MIN(p.post_date)                                                       AS pmtpostdate,
    MAX(lga.payment_code)                                                  AS pmtcode,
    MAX(lga.payment_check_number)                                          AS pmtchecknum,
    MAX(lga.payment_bank_reference)                                        AS pmtbankrefnum,
    MIN(p.location_code)                                                   AS pmtloccode,            -- payment location
    MAX(lga.deposit_location_code)                                         AS pmtdepositloccode,     -- deposit location
    MAX(pat.treatment_location_code)                                       AS pat_treatment_loccode, -- fallback #3
    c.ledger_item_guid                                                     AS chgguid,
    MAX(lc.code)                                                           AS chargecode,
    MAX(lc.cpt_code)                                                       AS cpt,
    MAX(ROUND(c.credit_amount + c.debit_amount, 2))                        AS chgbilled,
    p.post_date                                                            AS transdate,
    COALESCE(plc.orig_ticket_index, c.visit_guid)                          AS orig_ticket_index,
    CASE WHEN COALESCE(plc.orig_ticket_index, c.visit_guid) IS NULL
         THEN SUM(ROUND((p.credit_amount + p.debit_amount) * -1.00, 2))
         ELSE 0.00 END                                                     AS unappliedpmtamt,
    MAX(c.service_date)                                                    AS chgdos,
    MAX(p.deposit_date)                                                    AS pmtdepdate,
    SUM(ROUND((p.credit_amount + p.debit_amount) * -1.00, 2))              AS pmtsubamt
  FROM {{ ref('rtp_ft_ledger_new') }}           AS p
  JOIN (
    SELECT guid, payment_code, payment_check_number, payment_bank_reference, deposit_location_code
    FROM {{ ref('rtp_ft_ledger_additional') }}
    QUALIFY ROW_NUMBER() OVER (PARTITION BY guid ORDER BY guid) = 1
  ) AS lga
    ON lga.guid = p.ledger_item_guid
  LEFT JOIN {{ ref('rtp_ft_ledger_new') }}      AS c
    ON c.ledger_item_guid = p.apply_to_charge_guid
   AND c.entry_code = 'C'
  LEFT JOIN {{ ref('rtp_ft_ledger_charge') }}   AS lc
    ON lc.guid = c.ledger_item_guid
  LEFT JOIN (
    SELECT charge_index, orig_ticket_index, service_date
    FROM {{ ref('ledger_charge_src') }}
    QUALIFY ROW_NUMBER() OVER (PARTITION BY charge_index ORDER BY service_date DESC) = 1
  ) AS plc
    ON plc.charge_index = c.ledger_item_guid
  LEFT JOIN {{ ref('rtp_dm_patient') }}         AS pat
    ON pat.code = p.patient_code
  WHERE
    p.entry_code = 'P'
    AND p.is_payment_posting_virtual_adjustment = FALSE
    -- Filtering through end of 2026 per current date
    AND p.deposit_date BETWEEN '2023-01-01' AND '2026-12-31'
  GROUP BY
    p.ledger_item_guid,
    c.ledger_item_guid,
    p.post_date,
    COALESCE(plc.orig_ticket_index, c.visit_guid)
),

/* CTE to replace the slow nested EXISTS subquery */
non_patient_cases AS (
  SELECT DISTINCT 
    patient_number, 
    orig_ticket_index
  FROM {{ ref('ledger_charge_src') }}
  WHERE (
       case_code LIKE 'WE%'
    OR case_code LIKE 'RT%'
    OR case_code LIKE 'IS%'
    OR case_code LIKE 'MR%'
  )
),

loc_resolved AS (
  SELECT
    r.*,
    /* Flagging Non-Patient revenue early */
    CASE 
        WHEN npc.orig_ticket_index IS NOT NULL OR r.chargecode IN ('NS','NV') 
        THEN 1 ELSE 0 
    END AS is_non_patient_logic_flag,

    /* Deposit location lookups */
    loc_dep.rt_loc_id         AS dep_rt_loc_id,
    loc_dep.cost_center       AS dep_cost_center,
    loc_dep.ehr_system_name     AS dep_ehr_system_name,
    loc_dep.org_report_name   AS dep_org_report_name,
    loc_dep.billing_name      AS dep_billing_name,
    lt_dep.code               AS dep_code,
    lt_dep.name               AS dep_name,

    /* Payment location lookups */
    loc_pay.rt_loc_id         AS pay_rt_loc_id,
    loc_pay.cost_center       AS pay_cost_center,
    loc_pay.ehr_system_name     AS pay_ehr_system_name,
    loc_pay.org_report_name   AS pay_org_report_name,
    loc_pay.billing_name      AS pay_billing_name,
    lt_pay.code               AS pay_code,
    lt_pay.name               AS pay_name,

    /* Patient treatment location lookups */
    loc_pat.rt_loc_id         AS pat_rt_loc_id,
    loc_pat.cost_center       AS pat_cost_center,
    loc_pat.ehr_system_name     AS pat_ehr_system_name,
    loc_pat.org_report_name   AS pat_org_report_name,
    loc_pat.billing_name      AS pat_billing_name,
    lt_pat.code               AS pat_code,
    lt_pat.name               AS pat_name

  FROM raw r
  LEFT JOIN non_patient_cases npc 
    ON npc.patient_number = r.patnum 
    AND npc.orig_ticket_index = r.orig_ticket_index
  LEFT JOIN {{ ref('org_location_crosswalk') }} loc_dep ON loc_dep.rt_loc_id = r.pmtdepositloccode
  LEFT JOIN {{ ref('rtp_dm_location') }}         lt_dep  ON lt_dep.code = r.pmtdepositloccode
  LEFT JOIN {{ ref('org_location_crosswalk') }} loc_pay ON loc_pay.rt_loc_id = r.pmtloccode
  LEFT JOIN {{ ref('rtp_dm_location') }}         lt_pay  ON lt_pay.code = r.pmtloccode
  LEFT JOIN {{ ref('org_location_crosswalk') }} loc_pat ON loc_pat.rt_loc_id = r.pat_treatment_loccode
  LEFT JOIN {{ ref('rtp_dm_location') }}         lt_pat  ON lt_pat.code = r.pat_treatment_loccode
),

final_aggregation AS (
  SELECT
    COALESCE(pay_rt_loc_id,  pay_code,
             dep_rt_loc_id,  dep_code,
             pat_rt_loc_id,  pat_code)                       AS rt_loc_id,

    COALESCE(pay_ehr_system_name,  pay_name,
             dep_ehr_system_name,  dep_name,
             pat_ehr_system_name,  pat_name)                   AS ehr_system_name,

    COALESCE(pay_org_report_name,  dep_org_report_name,  pat_org_report_name) AS org_report_name,
    COALESCE(pay_cost_center,      dep_cost_center,      pat_cost_center)     AS cost_center,
    COALESCE(pay_billing_name,     dep_billing_name,     pat_billing_name)    AS billing_name,

    LAST_DAY(r.chgdos)                                      AS date_of_service,
    LAST_DAY(r.pmtdepdate)                                  AS deposit_month,

    SUM(r.pmtsubamt)                                        AS pmtsubamt,

    /* Optimized Non-Patient Revenue calculation */
    SUM(
      CASE
        WHEN COALESCE(pay_cost_center, dep_cost_center, pat_cost_center) = '1200'
          OR is_non_patient_logic_flag = 1
        THEN r.pmtsubamt
        ELSE 0
      END
    )                                                       AS non_patient_revenue,

    /* Optimized Patient Revenue calculation */
    SUM(
      CASE
        WHEN COALESCE(pay_cost_center, dep_cost_center, pat_cost_center) = '1200'
          OR is_non_patient_logic_flag = 1
        THEN 0
        ELSE r.pmtsubamt
      END
    )                                                       AS patient_revenue,

    SUM(CASE WHEN r.chargecode = 'NS' THEN r.pmtsubamt ELSE 0 END) AS no_show_revenue

  FROM loc_resolved r
  GROUP BY 1, 2, 3, 4, 5, 6, 7
)

SELECT * FROM final_aggregation
