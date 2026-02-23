{{ config(alias='ledger_rate') }}

WITH ledgerLockDate AS (
    SELECT MIN(mainLck.LockDate) AS LockDate -- If there's a problem getting the date, default to current (CEB 5/13/2025)
    FROM (
    SELECT TRY_TO_DATE(REPLACE(usrr.function,'DATE',''),'MM-dd-yy') AS LockDate
    FROM {{ ref('rtp_dm_user_rights') }} AS usrr
    WHERE usrr.code = '_ALL' AND usrr.function LIKE 'DATE%' AND usrr.rights = 'L'
    UNION ALL
    SELECT CURRENT_DATE() AS LockDate
    ) AS mainLck
)

SELECT
    lgr.patient_code AS patient_number,	
    lgr.service_date AS service_date,	
    lgr.case_number AS case_code,	
    LEFT(lgr.case_number, 2) AS case_code_prefix,	
    lgr.cpt_code AS cpt,		
    lgr.charge_code AS emr_charge_code,
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.ledger_item_guid ELSE COALESCE(lgr.apply_to_payment_adjustment_guid,lgr.apply_to_charge_guid) end) AS charge_index,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN cast(lgr.post_date as DATE) ELSE null END) AS charge_posting_date,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.add_date ELSE null END) AS charge_entry_date,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN chg.category_code ELSE null END) AS category_when_posted,	
    MAX(chgc.code) AS category_currently,
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.primary_financial_class_code ELSE null END) AS first_billed_financial_class,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.primary_insurance_code ELSE null END) AS first_billed_insurance_code,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.primary_insurance_bill_code ELSE null END) AS first_billed_insurance_resp_code,	
    MAX(lgr.primary_financial_class_code) AS primary_financial_class,	
    MAX(lgr.primary_insurance_code) AS primary_insurance_code,	
    MAX(lgr.primary_insurance_bill_code) AS primary_insurance_bill_resp_code,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.financial_class_code ELSE null END) AS current_financial_class,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.insurance_code ELSE null END) AS current_insurance_code, 	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.insurance_bill_code ELSE null END) AS current_insurance_resp_code,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_1_code ELSE null END) AS charge_modifier_1,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_2_code ELSE null END) AS charge_modifier_2,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_3_code ELSE null END) AS charge_modifier_3,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_4_code ELSE null END) AS charge_modifier_4,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_5_code ELSE null END) AS charge_modifier_5,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.charge_modifier_6_code ELSE null END) AS charge_modifier_6,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.diagnosis_1_code ELSE null END) AS diagnosis_code_1,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.diagnosis_2_code ELSE null END) AS diagnosis_code_2,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.diagnosis_3_code ELSE null END) AS diagnosis_code_3,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.diagnosis_4_code ELSE null END) AS diagnosis_code_4,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.place_of_service_code ELSE null END) AS charge_place_of_service,	
    SUM(CASE WHEN lgr.entry_code IN ('T','C') THEN round((lgr.credit_amount + lgr.debit_amount), 2) ELSE 0.00 END) AS charges_billed_amt,	
    SUM(CASE 
                WHEN lgr.entry_code IN ('T','C') THEN round((lgr.credit_amount + lgr.debit_amount), 2) 	
                WHEN lgr.entry_code = 'A' and lgr.is_charge_posting_virtual_adjustment = 1 THEN round((lgr.credit_amount + lgr.debit_amount), 2)	
                ELSE 0.00 	
        END) AS charges_expected_amt,	
    SUM(CASE WHEN lgr.entry_code = 'C' AND lgr.is_virtual_charge = FALSE THEN lgr.units ELSE 0.0 END) AS charge_units,	
    MAX(CASE WHEN lgr.entry_code = 'C' AND lgr.is_virtual_charge = FALSE THEN lgr.total_rvu ELSE 0.0 END) AS total_rvu,	
    SUM(CASE WHEN lgr.entry_code = 'C' and lgr.is_virtual_charge = 0 THEN 1 ELSE 0 END) AS charge_count,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.visit ELSE 0 END) AS visit_by_dos_case_doc,	
    SUM(CASE 	
        WHEN lgr.entry_code = 'A' and lgr.is_charge_posting_virtual_adjustment = 0 and lgr.is_payment_posting_virtual_adjustment = 0 and COALESCE(lgr.apply_to_payment_adjustment_guid,'') = '' and COALESCE(lgr.apply_to_charge_guid,'') <> '' THEN (round((lgr.credit_amount + lgr.debit_amount), 2)) * -1.00 	
        ELSE 0.00 	
        END) AS adjustment_amt,	
    SUM(CASE 	
        WHEN lgr.entry_code = 'A' and lgr.is_charge_posting_virtual_adjustment = 0 and lgr.is_payment_posting_virtual_adjustment = 0 
            and COALESCE(lgr.apply_to_payment_adjustment_guid,'') = '' and COALESCE(lgr.apply_to_charge_guid,'') <> ''
            and lgr.post_date <= lldate.LockDate THEN (round((lgr.credit_amount + lgr.debit_amount), 2)) * -1.00 	
        ELSE 0.00 	
        END) AS adjustment_amt_throughLock,
    SUM(CASE WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null THEN round(((lgr.credit_amount + lgr.debit_amount) * -1.00),2) ELSE 0.00 END) AS payment_amt,	
    SUM(CASE 
        WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null AND lgr.post_date <= lldate.LockDate THEN round(((lgr.credit_amount + lgr.debit_amount) * -1.00),2) 
        ELSE 0.00 
        END) AS payment_amt_throughLock,
    SUM(CASE 	
            WHEN lgr.entry_code IN ('T','C') THEN round(lgr.debit_amount + lgr.credit_amount,2)
            WHEN lgr.entry_code = 'A' and lgr.is_payment_posting_virtual_adjustment = 0 and lgr.apply_to_charge_guid is not null and lgr.apply_to_payment_adjustment_guid is null THEN round(lgr.debit_amount + lgr.credit_amount,2)
            WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null THEN round(lgr.debit_amount + lgr.credit_amount,2)
            ELSE 0	
        END) AS charge_balance_by_expected,	
    SUM(CASE 	
            WHEN lgr.entry_code IN ('T','C') AND lgr.post_date <= lldate.LockDate THEN round(lgr.debit_amount + lgr.credit_amount,2)
            WHEN lgr.entry_code = 'A' and lgr.is_payment_posting_virtual_adjustment = 0 and lgr.apply_to_charge_guid is not null 
                and lgr.apply_to_payment_adjustment_guid is null AND lgr.post_date <= lldate.LockDate THEN round(lgr.debit_amount + lgr.credit_amount,2)
            WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null AND lgr.post_date <= lldate.LockDate THEN round(lgr.debit_amount + lgr.credit_amount,2)
            ELSE 0	
        END) AS charge_balance_by_expected_throughLock,	
    CASE WHEN SUM( 	
        CASE 	
            WHEN lgr.entry_code IN ('T','C') THEN round((lgr.debit_amount + lgr.credit_amount),2)
            WHEN lgr.entry_code = 'A' and lgr.is_payment_posting_virtual_adjustment = 0 and lgr.apply_to_charge_guid IS NOT NULL and lgr.apply_to_payment_adjustment_guid IS null THEN round((lgr.credit_amount + lgr.debit_amount), 2)	
            WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null THEN round((lgr.debit_amount + lgr.credit_amount),2)
            ELSE 0	
            END) = 0 THEN 1 	
        ELSE 0 	
        END AS fully_adjudicated,	
    CASE WHEN SUM( 	
        CASE 	
            WHEN lgr.entry_code IN ('T','C') AND lgr.post_date <= lldate.LockDate THEN round((lgr.debit_amount + lgr.credit_amount),2)
            WHEN lgr.entry_code = 'A' and lgr.is_payment_posting_virtual_adjustment = 0 and lgr.apply_to_charge_guid IS NOT NULL 
                and lgr.apply_to_payment_adjustment_guid IS null AND lgr.post_date <= lldate.LockDate THEN round((lgr.credit_amount + lgr.debit_amount), 2)	
            WHEN lgr.entry_code = 'P' and lgr.apply_to_charge_guid is not null AND lgr.post_date <= lldate.LockDate THEN round((lgr.debit_amount + lgr.credit_amount),2)
            ELSE 0	
            END) = 0 THEN 1 	
        ELSE 0 	
        END AS fully_adjudicated_throughLock,
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.new_patient ELSE 0 END) AS new_patient,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.location_code ELSE null END) AS location_code,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.treating_provider_code ELSE null END) AS rendering_provider_code,		
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.billing_provider_code ELSE null END) AS billing_provider_code,		
    MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.referral_code ELSE null END) AS referring_provider_code,	
    MAX(CASE WHEN lgr.entry_code = 'C' THEN visit.appointment_type_codeas ELSE null END) AS appointment_type_code,	
    MAX(CASE WHEN lgr.entry_code IN ('P','A') THEN lgr.post_date ELSE null END) AS charge_last_pay_adj_date,
    lgr.orig_ticket_index as ticket_index,
    lgr.orig_ticket_index as orig_ticket_index,
    --MAX(CASE WHEN lgr.entry_code = 'C' THEN lgr.visit_guid ELSE null END) AS ticket_index,
    MAX(lldate.LockDate) AS Ledger_Lock_Date
    
FROM
    {{ ref('ledger_original') }} AS lgr	
LEFT JOIN {{ ref('rtp_ft_visit') }} AS visit 
    ON lgr.visit_guid = visit.guid
LEFT JOIN {{ ref('rtp_dm_charge') }} AS chg	
    ON lgr.charge_code = chg.code	
LEFT JOIN {{ ref('rtp_dm_charge_category') }} chgc	
     ON chg.category_code = chgc.code	
LEFT JOIN ledgerLockDate as lldate ON 1 = 1
GROUP BY	
    lgr.patient_code,	
    lgr.service_date,	
    lgr.case_number,
    lgr.orig_ticket_index,	
    lgr.charge_code,	
    lgr.cpt_code

