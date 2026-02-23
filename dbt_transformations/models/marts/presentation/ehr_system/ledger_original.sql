{{ config(alias='ledger_original') }}

WITH RECURSIVE OriginalGuid (guid, originalguid) AS (
    SELECT
        guid,
        guid AS originalguid
    FROM
        {{ ref('rtp_ft_visit') }}
    WHERE
        CASE WHEN correction_of_guid IS NOT NULL THEN correction_of_guid ELSE parent_guid END IS NULL
    UNION ALL
    SELECT
        t.guid,
        OriginalGuid.originalguid
    FROM
        {{ ref('rtp_ft_visit') }} t

    INNER JOIN
        OriginalGuid ON CASE WHEN t.correction_of_guid IS NOT NULL THEN t.correction_of_guid ELSE t.parent_guid END = OriginalGuid.guid
),

priIns AS (
    SELECT --TOP 1000
        vis.patient_code AS patient_code,
        vis.guid AS ticketindex,
        vis.case_number AS visitCaseCode,
        vis.service_datetime::date AS dos,
        pinsur.bill_code AS bc,
        pinsur.insurance_code AS insrCode,
        pinsur.guid AS priInsurGUID
        ,ROW_NUMBER() OVER(PARTITION BY vis.guid ORDER BY pinsur.case_number DESC, pinsur.bill_code ASC, pinsur.effective_from_date ASC) AS PriInsNum
        /*,(SELECT COUNT(DISTINCT multi.bill_code) FROM RTP_FT_PATIENT_INSURANCE AS multi 
        WHERE multi.patient_code = vis.patient_code AND vis.service_datetime::date BETWEEN multi.effective_from_date 
            AND IFNULL(multi.effective_to_date,CURRENT_DATE()) 
            AND multi.bill_code < 'P') AS BCCount -- Only used for validation and CAN BE REMOVED from live code (CEB 6/27/2024) */
    FROM {{ ref('rtp_ft_visit') }} AS vis
    LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS pinsur ON 
        UPPER(IFNULL(pinsur.bill_code,'')) <> 'P' 
        AND vis.patient_code = pinsur.patient_code
        AND (pinsur.effective_from_date <= vis.service_datetime::date AND IFNULL(pinsur.effective_to_date,CURRENT_DATE()) >= vis.service_datetime::date)
        AND IFNULL(pinsur.case_number,'00000') = (CASE 
            WHEN pinsur.case_number = vis.case_number THEN vis.case_number 
            ELSE CASE 
                WHEN (pinsur.case_number LIKE CONCAT(LEFT(vis.case_number,2),'%') AND pinsur.case_number = CONCAT(LEFT(vis.case_number,2),'000')) THEN CONCAT(LEFT(vis.case_number,2),'000') 
                ELSE '00000' END 
            END)
    /*WHERE --vis.service_datetime::date = '2024-06-03' --AND vis.parent_guid IS NULL
        vis.patient_code = '0533604' AND vis.service_datetime::date = '2024-06-03' -- Secondary BC of 'N' in RTBI and Gen 2, but not Raintree!! (CEB 6/27/2024)
        --vis.guid = '0PE8YN7RCQA' --Seems fine after ignoring X payers for secondary (CEB 6/27/2024) --'1JFOYR9NG2K' --Fine now (CEB 6/27/2024)
        */
),

secIns AS (
    SELECT pri.patient_code, pri.ticketindex, pri.visitCaseCode, pri.dos, --pri.BCCount, 
        pri.bc AS PrimaryBC, pri.insrCode AS PrimaryInsCode, pri.priInsurGUID AS PrimaryPatInsGUID,
        sinsur.bill_code AS SecondaryBC, sinsur.insurance_code AS SecondaryInsCode,
        sinsur.guid AS SecondaryPatInsGUID,
        ROW_NUMBER() OVER(PARTITION BY pri.ticketindex ORDER BY sinsur.case_number DESC, sinsur.bill_code ASC, sinsur.effective_from_date ASC) AS SecInsNum
    FROM priIns AS pri
    LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS sinsur ON sinsur.patient_code = pri.patient_code
        AND UPPER(IFNULL(sinsur.bill_code,'')) NOT IN ('P','X')
        AND UPPER(IFNULL(sinsur.bill_code,'')) > pri.bc 
        AND (sinsur.effective_from_date <= pri.dos AND IFNULL(sinsur.effective_to_date,CURRENT_DATE()) >= pri.dos)
        AND IFNULL(sinsur.case_number,'00000') = (CASE 
            WHEN sinsur.case_number = pri.visitCaseCode THEN pri.visitCaseCode 
            ELSE CASE 
                WHEN (sinsur.case_number LIKE CONCAT(LEFT(pri.visitCaseCode,2),'%') AND sinsur.case_number = CONCAT(LEFT(pri.visitCaseCode,2),'000')) THEN CONCAT(LEFT(pri.visitCaseCode,2),'000') 
                ELSE '00000' END 
            END)
    WHERE pri.PriInsNum = 1
),

ledger_original AS (
    SELECT
        lgr.id AS id,
        lgr.row_number AS row_number,
        lgr.patient_code AS patient_code,	
        lgr.service_date AS service_date,	
        lgr.case_number AS case_number,
        lchg.category_code AS category_code,	
        lchg.cpt_code AS cpt_code,
        lchg.code AS charge_code,
        lchg.case_guid AS case_guid,
        lgr.entry_code AS entry_code,
        lgr.ledger_item_guid AS ledger_item_guid,
        lgr.apply_to_payment_adjustment_guid AS apply_to_payment_adjustment_guid,
        lgr.apply_to_charge_guid AS apply_to_charge_guid,
        lgr.post_date AS post_date,
        lgr.add_datetime AS add_date,
        primins.financial_class_code AS primary_financial_class_code,
        secIns.PrimaryInsCode AS primary_insurance_code,
        secIns.SecondaryInsCode AS secondary_insurance_code,
        lgr.primary_insurance_bill_code AS primary_insurance_bill_code,
        ins.financial_class_code AS financial_class_code,
        pat.insurance_code AS insurance_code,
        lgr.insurance_bill_code AS insurance_bill_code,
        lchg.charge_modifier_1_code AS charge_modifier_1_code,
        lchg.charge_modifier_2_code AS charge_modifier_2_code,
        lchg.charge_modifier_3_code AS charge_modifier_3_code,
        lchg.charge_modifier_4_code AS charge_modifier_4_code,
        lchg.charge_modifier_5_code AS charge_modifier_5_code,
        lchg.charge_modifier_6_code AS charge_modifier_6_code,
        lchgdiag.diagnosis_1_code AS diagnosis_1_code,
        lchgdiag.diagnosis_2_code AS diagnosis_2_code,
        lchgdiag.diagnosis_3_code AS diagnosis_3_code,
        lchgdiag.diagnosis_4_code AS diagnosis_4_code,
        lchg.place_of_service_code AS place_of_service_code,
        lgr.credit_amount AS credit_amount,
        lgr.debit_amount AS debit_amount,
        lgr.is_charge_posting_virtual_adjustment AS is_charge_posting_virtual_adjustment,
        lchg_2.units AS units,
        lchg_2.total_rvu AS total_rvu,
        lgr.is_virtual_charge AS is_virtual_charge,
        lgr.visit AS visit,
        lgr.is_payment_posting_virtual_adjustment AS is_payment_posting_virtual_adjustment,
        lgr.new_patient AS new_patient,
        lgr.location_code AS location_code,
        lchg.treating_provider_code AS treating_provider_code,
        lgr.billing_provider_code AS billing_provider_code,
        lchg.referral_code AS referral_code,
        lgr.visit_guid AS visit_guid,
        ladd.is_copay_transfer,
        COALESCE(
          (
            SELECT COALESCE(
                     MAX(IFF(COALESCE(v.template_code,'') <> 'CCTCK',
                             COALESCE(v.parent_guid, v.correction_of_guid, og2.originalguid, v.guid), NULL)),
                     MAX(COALESCE(v.parent_guid, v.correction_of_guid, og2.originalguid, v.guid))
                   )
            FROM {{ ref('rtp_ft_visit') }} v
            LEFT JOIN OriginalGuid og2
              ON v.guid = og2.guid
            WHERE v.patient_code = lgr.patient_code
              AND v.case_number  = lgr.case_number
              AND v.service_datetime::date    = lgr.service_date
          ),
          COALESCE(v_ledger.parent_guid, v_ledger.correction_of_guid),
          og_from_ledger.originalguid,
          lgr.visit_guid
        ) AS orig_ticket_index


    FROM {{ ref('rtp_ft_ledger_new') }} AS lgr
    LEFT JOIN {{ ref('rtp_ft_ledger_additional') }} AS ladd
      ON lgr.ledger_item_guid = ladd.guid
    LEFT JOIN {{ ref('rtp_ft_ledger_charge') }} AS lchg
      ON lgr.apply_to_charge_guid = lchg.guid
    LEFT JOIN {{ ref('rtp_ft_ledger_charge_diagnosis') }} AS lchgdiag
      ON lgr.apply_to_charge_guid = lchgdiag.guid
    LEFT JOIN {{ ref('rtp_ft_ledger_charge') }} AS lchg_2
      ON lgr.ledger_item_guid = lchg_2.guid
    LEFT JOIN secIns
      ON lgr.visit_guid = secIns.ticketindex AND secIns.SecInsNum = 1
    LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS pat_prim
      ON secIns.PrimaryPatInsGUID = pat_prim.guid
    LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS pat
      ON lgr.insurance_guid = pat.guid
    LEFT JOIN {{ ref('rtp_dm_insurance') }} AS ins
      ON pat.insurance_code = ins.code
    LEFT JOIN {{ ref('rtp_dm_insurance') }} AS primins
      ON pat_prim.insurance_code = primins.code
    LEFT JOIN OriginalGuid og_from_ledger
      ON lgr.visit_guid = og_from_ledger.guid
    LEFT JOIN {{ ref('rtp_ft_visit') }} v_ledger
      ON v_ledger.guid = lgr.visit_guid
)

SELECT * FROM ledger_original