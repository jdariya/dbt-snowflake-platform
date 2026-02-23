WITH abaEIList AS (
    SELECT DISTINCT cust.code AS location_code
    FROM {{ref('rtp_dm_custom_table_value')}} AS cust 
    WHERE cust.custom_table_code = 'GLREG' 
    AND cust.filter IN ('ABA','EI')
),

total_visits AS (
    SELECT
    patient_code,
    case_number,
    SUM(CASE WHEN is_history_record = false AND status_code IN ('I', 'O') THEN 1 ELSE 0 END) AS total_real_visits
    from {{ref('rtp_ft_appointment')}}
    WHERE TYPE_CODE <> 'HOLD'
    group by patient_code, case_number
)

select 
    rcd.guid AS case_index,
    rcd.patient_code AS patient_number,
    rcd.key_provider_code as provider_code,
    rcd.location_code as location_code,
    cc.cost_center_code  AS department_code,
    -- Coalesce(rcd.care_end_date, rcd.discharge_note_datetime) AS "Appointment_Date", -- can not get discharge_datetime because we do not have case additional
    rcd.care_end_date AS appointment_date,
    'Dummy Discharge Record' as appointment_type,
    tv.TOTAL_REAL_VISITS as total_real_visits,
    fc.name as primary_financial_class
        -- get from rtp_dm_insurance.financial_class_code
    --  CASE --Case statement can be replaced with a join to [stg].[financial_class]  
    --         WHEN ins.financial_class_code IS NULL THEN 'Other'
    --         WHEN ins.financial_class_code = 'Aetna' THEN 'Aetna'
    --         WHEN ins.financial_class_code = 'ALTFU' THEN 'Alternative Funding'
    --         WHEN ins.financial_class_code = 'ATTY' THEN 'Attorney'
    --         WHEN ins.financial_class_code = 'AUPL' THEN 'Auto & Personal Liability'
    --         WHEN ins.financial_class_code = 'BCBS' THEN 'Blue Cross Blue Shield'
    --         WHEN ins.financial_class_code = 'Cigna' THEN 'Cigna'
    --         WHEN ins.financial_class_code = 'COMM' THEN 'Commercial (other)'
    --         WHEN ins.financial_class_code = 'EISTA' THEN 'EI State Program'
    --         WHEN ins.financial_class_code = 'MA' THEN 'Medicare Advantage'
    --         WHEN ins.financial_class_code = 'MC' THEN 'Medicare'
    --         WHEN ins.financial_class_code = 'MD' THEN 'Medicaid'
    --         WHEN ins.financial_class_code = 'MDA' THEN 'Medicaid Advantage'
    --         WHEN ins.financial_class_code = 'SP' THEN 'Self Pay'
    --         WHEN ins.financial_class_code = 'TEMP' THEN 'Temporary Theraplay FOC FC'
    --         WHEN ins.financial_class_code = 'UHC' THEN 'United Health Care'
    --         WHEN ins.financial_class_code = 'VA' THEN 'Veteran Affairs/Tricare/Champus'
    --         WHEN ins.financial_class_code = 'WC' THEN 'Work Comp'
    --         WHEN ins.financial_class_code = 'XC' THEN 'Customer (invoicing, etc)'
    --         ELSE ins.financial_class_code
    --     END AS primary_financial_class
        -- ,CONCAT(Coalesce(rcd.end_date, rcd.discharge_date), rcd.location_code, rcd.location_code) AS _Key
        -- ,CONCAT(Coalesce(rcd.end_date, rcd.discharge_date), rcd.location_code) AS _Key2
        ,CONCAT(rcd.care_end_date, rcd.location_code, rcd.location_code) AS _key
        ,CONCAT(rcd.care_end_date, rcd.location_code) AS _key2
from {{ref('rtp_ft_case')}} rcd  
LEFT JOIN total_visits tv on tv.patient_code = rcd.patient_code and tv.case_number = rcd.number
LEFT JOIN {{ref('rtp_dm_location')}} loc on loc.code = rcd.location_code
LEFT JOIN  abaEIList                            abaEI           ON abaEI.location_code = rcd.location_code	
------ Below is to get primary_financial_class 	
LEFT JOIN {{ref('rtp_lk_case_payor')}}
ON rcd.guid = rtp_lk_case_payor.case_guid
LEFT JOIN {{ref('rtp_ft_patient_insurance')}} pi
ON rtp_lk_case_payor.primary_insurance_guid = pi.guid
LEFT JOIN {{ref('rtp_dm_insurance')}} ins
ON pi.insurance_code = ins.code
LEFT JOIN {{ref('rtp_dm_financial_class')}} fc
ON ins.financial_class_code = fc.code
LEFT JOIN {{ref('cost_center')}} cc                   
ON cc.rt_location_id = loc.code

where 1=1 
    AND TO_DATE(rcd.create_datetime) between DATE_TRUNC(QUARTER, DATEADD(QUARTER, -36, CURRENT_DATE())) and CURRENT_DATE()
    and rcd.patient_code is not null
    and rcd.patient_code not in ('0000000')
    and tv.total_real_visits > 0
    and    (CASE 
            WHEN rcd.care_end_date IS NOT NULL 
                THEN rcd.care_end_date 
                   ELSE Null end )  is not null
    and key_provider_code is not null
    AND abaEI.location_code IS NULL 