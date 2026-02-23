{{ config(alias='ledger_charge_cpt_visit_detail') }}

WITH unique_provider AS (
   SELECT distinct 
        prov.code, 
        prov.name
   FROM 
        {{ ref('rtp_dm_provider') }} prov
),

cpt_group_count AS (
  SELECT 
      CAST(chga.cpt AS VARCHAR(20)) AS cpt, 
      CAST(chga.ticket_index AS VARCHAR(20)) AS ticket_index, 
      CAST(chga.service_date AS DATE) AS DOS, 
      CAST(chga.patient_number AS VARCHAR(25)) AS Pat_Num, 
      chga.case_code AS Case_Code, 
      CAST(MAX(l.region) AS VARCHAR(80)) AS Location_Region, 
      CAST(MAX(loc.name) AS VARCHAR(80)) AS Location_Name, 
      CAST(MAX(loc.code) AS VARCHAR(5)) AS Loc_Code,
      CAST(SUM(chga.charge_count) AS SMALLINT) AS Charge_Count, 
      COALESCE(MAX(priFc.name), 'Self Pay')::VARCHAR(50) AS Curr_Primary_FC,
      CAST(MAX(chga.primary_insurance_code) AS VARCHAR(5)) AS Curr_Primary_Ins_Code, 
      CAST(MAX(chga.primary_insurance_name) AS VARCHAR(80)) AS Curr_Primary_Name, 
      CAST(MAX(secFc.name) AS VARCHAR(50)) AS Curr_Secondary_FC, 
      CAST(MAX(chga.secondary_insurance_code) AS VARCHAR(5)) AS Curr_Secondary_Ins_Code,
      CAST(MAX(chga.secondary_insurance_name) AS VARCHAR(80)) AS Curr_Secondary_Name, 
      CAST(SUM(chga.charges_billed_amt) AS DECIMAL(18,2)) AS Charges_Billed, 
      CAST(SUM(chga.charges_expected_amt) AS DECIMAL(18,2)) AS Charges_Expected, 
      CAST(SUM(chga.payment_amt) AS DECIMAL(18,2)) AS Payments, 
      CAST(SUM(chga.adjustment_amt) AS DECIMAL(18,2)) AS Adjustments, 
      CAST(CASE WHEN ROUND(SUM(chga.fully_adjudicated),2) = ROUND(SUM(chga.charge_count),2) OR ROUND(SUM(charge_balance_by_expected),2) = 0 THEN 1 ELSE 0 END AS BOOLEAN) AS Fully_Adjudicated,
      CAST(SUM(chga.charge_units) AS DECIMAL(10,2)) AS Charge_Units, 
      CAST(MAX(prov.name) AS VARCHAR(120)) AS Provider_Name, 
      CAST(MAX(chga.rendering_provider_code) AS VARCHAR(5)) AS Provider_Code, 
      CAST(SUM(chga.charge_balance_by_expected) AS DECIMAL(18,2)) AS Balance, 
      CAST(SUM(chga.visit_by_dos_case_doc) AS SMALLINT) AS Visit_Iter,
      CAST(MAX(appointment_type_code) AS VARCHAR(120)) AS visit_type_code
  FROM 
      {{ ref('ledger_charge_src') }}  AS chga
  LEFT JOIN {{ ref('rtp_dm_location') }} AS loc ON loc.code = chga.location_code
  LEFT JOIN {{ ref('rtp_dm_location_i00255') }} l ON l.code = chga.location_code
  LEFT JOIN {{ ref('rtp_dm_financial_class') }} AS priFC ON priFC.CODE = chga.primary_financial_class
  LEFT JOIN {{ ref('rtp_dm_financial_class') }} AS secFC ON secFC.CODE = chga.secondary_financial_class
  LEFT JOIN  unique_provider AS prov ON prov.CODE = chga.rendering_provider_code
  GROUP BY chga.service_date, chga.patient_number, chga.ticket_index, chga.cpt, chga.case_code
),

total_counts AS (
    SELECT
        chg.PATIENT_NUMBER, 
        chg.SERVICE_DATE, 
        chg.case_code,
        SUM(charges_billed_amt) AS TOTAL_CHARGE_BILLED_AMT,
        SUM(charge_units) AS TOTAL_CHARGE_UNITS
    FROM {{ ref('ledger_charge_src') }} chg
    GROUP BY chg.PATIENT_NUMBER, chg.SERVICE_DATE, chg.case_code 
),

fee_per_service AS (
    SELECT DISTINCT
        ins,
        CASE 
            WHEN HAS_VR = '1' THEN 0
            ELSE 1
        END AS fee_per_service
    FROM {{source("FEE_PER_SERVICE", "LATEST_CHARGE_FEE_SCHEDULE_COVERAGE_ANALYSIS_INS_TABLE")}} idr 
),

appointment_type AS (
    SELECT 
        DISTINCT GUID, TYPE_CODE, CASE_NUMBER
    FROM 
        {{ ref('rtp_ft_appointment') }}
    WHERE TYPE_CODE is not null
),

percentage_calculations AS (
    SELECT 
        agg.ticket_index,
        agg.dos,
        agg.pat_num,
        agg.case_code,
        agg.location_region,
        agg.location_name,
        agg.loc_code,
        agg.charge_count,
        agg.curr_primary_fc,
        agg.curr_primary_ins_code,
        agg.curr_primary_name,
        agg.curr_secondary_fc,
        agg.curr_secondary_ins_code,
        agg.curr_secondary_name,
        agg.Charges_Billed,
        agg.Charges_Expected,
        agg.Payments,
        agg.ADJUSTMENTS as ADJUSTMENTS,
        agg.fully_adjudicated,
        agg.provider_name,
        agg.provider_code,
        agg.balance,
        agg.visit_iter,
        agg.CPT,
        fps.fee_per_service,
        agg.charge_units,
        total.TOTAL_CHARGE_UNITS,
        ROUND(
            CASE 
                WHEN TOTAL_CHARGE_UNITS = 0 THEN 0
                ELSE agg.CHARGE_UNITS / TOTAL_CHARGE_UNITS
            END, 
        2) AS UTILIZATION_PERCENTAGE,
        CASE 
            WHEN agg.CPT IN ('97161', '97162', '97163') THEN TRUE
            ELSE FALSE 
        END AS IS_IE,
        CASE 
            WHEN agg.CPT IN ('97140') THEN TRUE
            ELSE FALSE 
        END AS IS_MANUAL,
        CASE 
            WHEN agg.CPT IN ('97530','97110','97112') THEN TRUE
            ELSE FALSE 
        END AS IS_ACTIVE,
        CASE 
            WHEN agg.CPT IN ('97010','97012','97014', '97022', '97018', '97026', '97016', '97597', 'G0283', '97011', '97033', '97035') THEN TRUE
            ELSE FALSE 
        END AS IS_PASSIVE,
        CASE
            WHEN agg.CPT IN ('97164','97168') THEN TRUE
            ELSE FALSE 
        END AS IS_RE_EVALUATION,
        CASE 
            WHEN agg.CPT NOT IN ('97161', '97162', '97163','97140','97530','97110','97112','97010','97012','97014', '97022', '97018', '97026', '97016', '97597', 'G0283', '97011', '97033', '97035','97164','97168') THEN TRUE
            ELSE FALSE 
        END AS IS_OTHER_TREATMENTS,
        t.CODE AS APPT_CODE,
        t.NAME AS APPT_TYPE_NAME
    FROM cpt_group_count agg 
    LEFT JOIN total_counts total ON agg.PAT_NUM = total.PATIENT_NUMBER AND agg.DOS = TO_DATE(total.SERVICE_DATE) and agg.CASE_CODE = total.case_code
    LEFT JOIN fee_per_service fps ON agg.curr_primary_ins_code = fps.ins
    LEFT JOIN {{ ref('rtp_dm_appointment_type') }} t on agg.visit_type_code = t.code
    ORDER BY TICKET_INDEX
)

SELECT * FROM percentage_calculations