{{ config(alias='CASE_DETAIL') }}

{% set Start_Date = "dateadd('quarter', datediff('quarter', to_date('1970-01-01'), dateadd('quarter', -12, current_date())), to_date('1970-01-01'))" %}
{% set End_Date = "current_date()" %}
{% set Beginning_Of_4_Weeks_Ago = "dateadd('week', -4, dateadd('day', - date_part('dow', current_date()) + 1, current_date()))" %}
{% set End_Of_Last_Week = "dateadd('week', -1, dateadd('day', 7 - date_part('dow', current_date()), current_date()))" %}

WITH first_kept_appoint_date AS (
    SELECT 
        patient_code, 
        case_number, 
        MIN("DATETIME"::date) AS first_kept_appoint_date
    FROM 
        {{ ref('rtp_ft_appointment')}}
    WHERE 
        is_history_record = FALSE 
        AND status_code IN ('I','O') 
    GROUP BY 
        patient_code, 
        case_number
),

first_evaluation_date AS (
    SELECT 
        patient_code, 
        case_number,  
        MIN(a."DATETIME"::date) AS first_evaluation_date
    FROM 
         {{ ref('rtp_ft_appointment')}} a
    JOIN 
        {{ ref('rtp_dm_appointment_type')}} t ON a.type_code = t.code
    WHERE 
        status_code IN ('I','O') 
    GROUP BY 
        patient_code, 
        case_number 
),

rtp_ft_authorization AS (
    SELECT *
    FROM 
        (SELECT *,
        ROW_NUMBER() OVER (PARTITION BY PATIENT_CODE, CASE_NUMBER ORDER BY CREATE_DATETIME DESC) AS rn
        FROM 
           {{ ref('rtp_ft_authorization')}}
        WHERE  UPPER(STATUS) IN ('ACTIVE', 'PENDING', 'EXPIRED'))
    WHERE RN = 1
),

calendar_sums AS (
    SELECT 
        cas.create_datetime,
        fed.first_evaluation_date,
        SUM(CASE WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 ELSE 0 END) AS weekday_sum
    FROM 
        {{ ref('rtp_ft_case')}} cas
    LEFT JOIN 
        first_evaluation_date fed ON fed.patient_code = cas.patient_code AND fed.case_number = cas.number
    LEFT JOIN 
        {{ ref('calendar_dim')}} cal ON cal.DATE_AT BETWEEN TO_DATE(cas.create_datetime) AND TO_DATE(fed.first_evaluation_date)
    GROUP BY 
        cas.create_datetime, 
        fed.first_evaluation_date
),

providers AS (
    SELECT 
        v.patient_code,
        v.case_number,
        COUNT(DISTINCT(v.treating_provider_code)) AS total_treating_providers,
        COUNT(DISTINCT(CASE WHEN v.treating_provider_code = cas.key_provider_code THEN v.guid END)) 
        AS key_provider_visits
    FROM {{ ref('rtp_ft_visit')}} v
    LEFT JOIN 
        {{ ref('rtp_ft_case')}} cas ON v.patient_code = cas.patient_code
        AND v.case_number = cas.number
    WHERE 
        is_amended = FALSE
        AND is_no_visit = FALSE
        AND note_type NOT IN ('X') 
        AND sign_datetime IS NOT NULL 
    GROUP BY 
        v.patient_code, 
        v.case_number
),
visit_dates AS (
    SELECT
        patient_code,
        case_number,
        MAX(CASE WHEN is_history_record = false AND status_code IN ('O', 'I') THEN datetime::date END) AS LATEST_VISIT_DATE,
        SUM(CASE WHEN is_history_record = false AND status_code IN ('I', 'O') THEN 1 ELSE 0 END) AS TOTAL_ACTUAL_VISITS,
        SUM(CASE WHEN is_history_record = false THEN 1 ELSE 0 END) AS TOTAL_SCHEDULED_VISITS,
        MIN(CASE WHEN is_history_record = false AND status_code IS NULL THEN datetime::date END) AS NEXT_VISIT_DATE
    FROM 
        {{ ref('rtp_ft_appointment')}}
    GROUP BY 
        patient_code, 
        case_number
),

rtp_ft_past_medical_history AS (
    SELECT *
    FROM(
        SELECT
        PATIENT_CODE,
        CASE_NUMBER,
        DATETIME::DATE AS MEDICAL_HISTORY_DATE,
        CASE 
            WHEN TEMPLATE_CODE = 'PMHN' THEN 'GENERAL' 
            WHEN TEMPLATE_CODE = 'PPMH' THEN 'PED'
            WHEN TEMPLATE_CODE = 'PMH' THEN 'ADULT' 
        END AS MEDICAL_HISTORY_TYPE,
        is_smoker,
        CASE 
            WHEN is_chronic_back_pain = TRUE 
                OR is_chronic_neck_pain = TRUE 
                OR is_closed_head_injury = TRUE 
            THEN 1 ELSE 0 
        END AS chronic_pain_or_injury,
        is_depression,
        is_using_mobility_equipment ,
        is_living_alone ,
        is_osteoarthritis,
        is_osteoporosis,
        ROW_NUMBER() OVER (
            PARTITION BY PATIENT_CODE 
            ORDER BY
                CASE
                    WHEN CASE_NUMBER IS NOT NULL THEN 1
                    ELSE 2
                END,
                DATETIME DESC
        ) AS rank
    FROM {{ ref('rtp_ft_past_medical_history')}}
    )
    WHERE rank = 1 
),

plan_of_care_visits AS (
    SELECT 
        tx1.patient_code, 
        tx1.case_number, 
        MAX(tx1.active_poc_frequency) AS active_poc_frequency,
        MAX(tx1.active_poc_frequency_type_code) AS active_poc_frequency_type_code,
        MAX(tx1.active_poc_used) AS active_poc_used, 
        MAX(tx1.active_poc_total) AS active_poc_total,
        MAX(tx1.active_poc_total) - MAX(tx1.active_poc_used) AS active_poc_remaining,
        MAX(tx1.poc_total) AS poc_total, 
        MAX(tx1.poc_used) AS poc_used
    FROM {{ ref('rtp_ft_visit')}} tx1 
    JOIN (
        SELECT 
            patient_code, 
            case_number, 
            MAX(service_datetime) AS last_service_datetime,
            MAX(CONCAT(service_datetime, sign_datetime)) AS last_sign_off_date
        FROM {{ ref('rtp_ft_visit')}}
        WHERE (sign_datetime IS NOT NULL 
            OR (sign_datetime IS NULL AND note_type IN ('Conversion Note','Initial Evaluation')))
            AND note_type NOT IN ('X') 
            AND is_amended = FALSE
        GROUP BY patient_code, case_number) 
    AS tx2
    ON tx1.patient_code=tx2.patient_code 
    AND tx1.case_number=tx2.case_number 
    AND tx1.service_datetime=tx2.last_service_datetime
    AND (CASE WHEN last_sign_off_date IS NOT NULL THEN tx1.sign_datetime = SUBSTRING(tx2.last_sign_off_date, 24, 23) ELSE 1=1 END)
    WHERE 
        tx1.is_amended = FALSE
        AND (sign_datetime IS NOT NULL 
        OR (sign_datetime IS NULL AND note_type IN ('Conversion Note','Initial Evaluation')))
        AND note_type NOT IN ('X') 
    GROUP BY 
        tx1.patient_code, 
        tx1.case_number
),

plan_of_care_start_and_end AS (
    SELECT DISTINCT
        rtp_ft_case.guid AS guid,
        MAX(rtp_ft_visit.active_poc_start_date) AS plan_of_care_start_date,
        MAX(rtp_ft_visit.active_poc_end_date) AS plan_of_care_end_date
    FROM {{ ref('rtp_ft_case')}}
    LEFT JOIN 
        {{ ref('rtp_ft_visit')}} ON (rtp_ft_case.patient_code = rtp_ft_visit.patient_code 
        AND rtp_ft_case.number = rtp_ft_visit.case_number)
    GROUP BY 
        rtp_ft_case.guid
),

weekly_visits AS (
    SELECT 
        case_number, 
        patient_code,
        COUNT(DISTINCT(date_trunc('week', rtp_ft_appointment.datetime::DATE + 1)::DATE - 1)) AS unique_weekly_visits,
    FROM {{ ref('rtp_ft_appointment')}}
    LEFT JOIN 
        {{ ref('rtp_dm_appointment_type')}} ON rtp_ft_appointment.type_code = rtp_dm_appointment_type.code
    WHERE 
        rtp_ft_appointment.is_history_record = FALSE 
        AND rtp_ft_appointment.status_code IN ('I', 'O')
        AND (rtp_dm_appointment_type.limit NOT IN ('NV', 'BLOCK')
        OR rtp_dm_appointment_type.limit IS NULL)
    GROUP BY 
        case_number, 
        patient_code
),

core_units_prefix_array AS (
    SELECT 
        SPLIT(description_2, ' ') AS core_units_prefix
    FROM 
        {{ ref('rtp_dm_custom_table_value')}}
    WHERE CODE = 'CUCEX'
),

core_units_prefix_flatten AS (
    SELECT 
        DISTINCT TRIM(value, '"') AS core_units_prefix
    FROM 
        core_units_prefix_array,
        LATERAL FLATTEN(input => core_units_prefix)
),

ledger AS (
    SELECT 
    ledger.CASE_GUID,
    SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE IN ('C','T')
        THEN ROUND(credit_amount + debit_amount, 2) else 0 
        END) AS INSURANCE_CHARGES_BILLED,
    SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE IN ('C', 'T')
            OR IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = TRUE 
        THEN ROUND(credit_amount + debit_amount, 2) else 0 
        END) AS expected_insurance_charges,
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'P' 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount, 2)  else 0 
        END) AS paid_insurance_charges,
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'A' 
            AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount, 2)  else 0 
        END) AS INSURANCE_ADJUSTED_BY_BILLED,  
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'A' 
            AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false
            AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount, 2)  ELSE 0 
        END) AS INSURANCE_ADJUSTED_BY_EXPECTED,   
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') AND ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount, 2)  else 0 END) AS PATIENT_CHARGES_BILLED,
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount, 2) 
             WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount, 2)  
             ELSE 0 END)
    ELSE 0 END) AS expected_patient_charges,
    -1*SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') 
             AND ENTRY_CODE = 'P' 
             AND APPLY_TO_CHARGE_GUID IS NOT NULL 
             THEN ROUND(credit_amount + debit_amount, 2)  ELSE 0 
        END) AS paid_patient_charges,
    -1*SUM(CASE WHEN 
        INSURANCE_BILL_CODE IN ('P','O') 
        AND ENTRY_CODE = 'A' 
        AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
        AND APPLY_TO_CHARGE_GUID IS NOT NULL 
    THEN ROUND(credit_amount + debit_amount, 2)  ELSE 0 
    END) AS PATIENT_ADJUSTED_BY_BILLED,
    -1*SUM(CASE WHEN 
        INSURANCE_BILL_CODE IN ('P','O') 
        AND ENTRY_CODE = 'A' 
        AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false
        AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
        AND APPLY_TO_CHARGE_GUID IS NOT NULL 
    THEN ROUND(credit_amount + debit_amount, 2)  ELSE 0 
    END) AS PATIENT_ADJUSTED_BY_EXPECTED,
    SUM(CASE WHEN INSURANCE_BILL_CODE NOT IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount, 2) 
                WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount, 2) 
        ELSE 0 END)
        - (-1*(CASE WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount, 2) ELSE 0 END))
        - (-1* (CASE WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = FALSE AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = FALSE THEN credit_amount + debit_amount ELSE 0 END))
    ELSE 0 END) AS INSURANCE_BALANCE,
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount, 2)
             WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount, 2) ELSE 0 END)
             - (-1 * (CASE WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount, 2) ELSE 0 END))
             - (-1 * (CASE WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false and IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false then ROUND(credit_amount + debit_amount, 2) ELSE 0 END))
    ELSE 0 END) AS PATIENT_BALANCE,
    SUM(CASE WHEN ENTRY_CODE = 'C' THEN UNITS END) AS total_units,
    SUM(CASE WHEN CPT_CODE NOT IN ('X7001','X7002','X7003','X7004','X7005') AND ENTRY_CODE = 'C' THEN UNITS ELSE 0 END) AS UNITS_WOXCODES_TOTAL,
    SUM(CASE WHEN (ledger.charge_code IN ('B001', 'B005', 'B004', 'B002', 'B003', 'B009') 
        OR  cat.code='CORE' )
        AND core.core_units_prefix is null
        AND ledger.entry_code='C' THEN ledger.units ELSE 0 END) 
    AS CORE_UNITS,	
    SUM(CASE WHEN (ledger.charge_code IN ('B001', 'B005', 'B004', 'B002', 'B003', 'B009') 
        OR  cat.code='CORE' )
        AND ledger.cpt_code NOT IN ('X7001' , 'X7002' , 'X7003' , 'X7004' , 'X7005' ) 
        AND core.core_units_prefix is null
        AND ledger.entry_code='C' THEN ledger.units ELSE 0 END) 
    AS CORE_UNITS_WOX_CODES_TOTAL,
    SUM(CASE 
            WHEN ENTRY_CODE = 'T' 
                AND is_copay_transfer = TRUE 
                AND insurance_bill_code = 'P' 
            THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END)
        AS  COPAY_REQUIRED,
    SUM(CASE 
            WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount, 2)
            WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount,2)
            ELSE 0 
        END)
        - SUM(-1*CASE 
                WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount, 2) 
                ELSE 0 
            END)
        - SUM(-1*(CASE 
                WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = FALSE AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT=FALSE THEN ROUND(credit_amount + debit_amount, 2) 
                ELSE 0 
            END))
        AS CASE_LEDGER_BALANCE
    FROM {{ ref('ledger_original')}} ledger
    LEFT JOIN {{ ref('rtp_dm_charge_category')}} cat ON ledger.CHARGE_CODE = cat.CODE
    LEFT JOIN core_units_prefix_flatten core on SUBSTRING(ledger.case_number, 1, 2) = core_units_prefix  
    GROUP BY ledger.CASE_GUID
),

dischargeDate AS(
    SELECT 
        vis.patient_code, 
        vis.case_number, 
        MAX(vis.service_datetime::date) AS DISCHARGE_DATE
    FROM {{ ref('rtp_ft_visit') }} AS vis
    WHERE UPPER(vis.note_type) LIKE '%DISCHARGE%' AND vis.parent_guid IS NULL
    GROUP BY vis.patient_code, vis.case_number
),

latest_Visit_with_Posted_POC AS ( 
SELECT tx1.patient_code, tx1.case_number,
MAX(tx1.active_poc_frequency) AS active_poc_frequency,
MAX(tx1.active_poc_used) AS active_poc_used,
MAX(tx1.active_poc_total) AS active_poc_total,
MAX(tx1.poc_total) AS poc_total, MAX(tx1.poc_used) AS poc_used,
MAX(tx2.active_poc_start_date) AS active_poc_start_date,
MAX(tx2.active_poc_end_date) AS active_poc_end_date 
FROM {{ ref('rtp_ft_visit') }} tx1 
JOIN ( 
    SELECT patient_code, case_number, MAX(service_datetime) AS last_service_datetime, MAX(CONCAT(service_datetime, sign_datetime)) AS last_sign_off_date, MAX(active_poc_start_date) AS active_poc_start_date, MAX(active_poc_end_date) AS active_poc_end_date FROM {{ ref('rtp_ft_visit') }}
    WHERE (sign_datetime IS NOT NULL OR (sign_datetime IS NULL AND note_type IN ('Conversion Note', 'Initial Evaluation'))) AND note_type NOT IN ('X') AND is_amended = False GROUP BY patient_code, case_number )
    AS tx2 ON tx1.patient_code = tx2.patient_code AND tx1.case_number = tx2.case_number AND tx1.service_datetime = tx2.last_service_datetime AND (CASE WHEN tx2.last_sign_off_date IS NOT NULL THEN tx1.sign_datetime = SUBSTRING(tx2.last_sign_off_date, 24, 23) ELSE 1=1 END) WHERE tx1.is_amended = False AND (tx1.sign_datetime IS NOT NULL OR (tx1.sign_datetime IS NULL AND tx1.note_type IN ('Conversion Note', 'Initial Evaluation'))) AND tx1.note_type NOT IN ('X') GROUP BY tx1.patient_code, tx1.case_number
),

pending_Visits AS ( 
SELECT DISTINCT 
rtp_ft_appointment.patient_code, rtp_ft_appointment.case_number, COUNT(rtp_ft_appointment.guid) AS pending_visits FROM {{ ref('rtp_ft_appointment') }} rtp_ft_appointment
JOIN latest_Visit_with_Posted_POC ON rtp_ft_appointment.patient_code = latest_Visit_with_Posted_POC.patient_code AND rtp_ft_appointment.case_number = latest_Visit_with_Posted_POC.case_number 
WHERE (rtp_ft_appointment.status_code = '' OR rtp_ft_appointment.status_code IS NULL) AND rtp_ft_appointment.is_history_record = 'false' AND rtp_ft_appointment.datetime BETWEEN latest_Visit_with_Posted_POC.active_poc_start_date AND latest_Visit_with_Posted_POC.active_poc_end_date 
GROUP BY rtp_ft_appointment.patient_code, rtp_ft_appointment.case_number HAVING COUNT(rtp_ft_appointment.guid) > 0 
),

planOfCareVisitsNotSched AS ( 
    SELECT DISTINCT 
        rtp_ft_case.patient_code as patient, 
        rtp_ft_case.number as case_code,
        SUM(latest_Visit_with_Posted_POC.active_poc_total) AS active_poc_total,
        SUM(latest_Visit_with_Posted_POC.active_poc_used) AS active_poc_used,
        SUM(latest_Visit_with_Posted_POC.active_poc_total - latest_Visit_with_Posted_POC.active_poc_used) AS remaining_poc,
        SUM(CASE WHEN (latest_Visit_with_Posted_POC.active_poc_total - latest_Visit_with_Posted_POC.active_poc_used) IS NOT NULL THEN (latest_Visit_with_Posted_POC.active_poc_total - latest_Visit_with_Posted_POC.active_poc_used) ELSE 0 END) - SUM(CASE WHEN Pending_Visits.pending_visits IS NOT NULL THEN Pending_Visits.pending_visits ELSE 0 END) AS PlanOfCareVisitsNotSched
    FROM {{ ref('rtp_ft_case') }} rtp_ft_case
    LEFT OUTER JOIN pending_Visits ON rtp_ft_case.number = pending_Visits.case_number AND rtp_ft_case.patient_code = pending_Visits.patient_code 
    LEFT OUTER JOIN {{ ref('rtp_dm_location') }} rtp_dm_location ON rtp_ft_case.location_code = rtp_dm_location.code 
    LEFT OUTER JOIN latest_Visit_with_Posted_POC ON rtp_ft_case.patient_code = latest_Visit_with_Posted_POC.patient_code AND rtp_ft_case.number = latest_Visit_with_Posted_POC.case_number 
    GROUP BY rtp_ft_case.patient_code, rtp_ft_case.number HAVING SUM(latest_Visit_with_Posted_POC.active_poc_total) > 0
),

coInsSelfPayCalculation AS (
    SELECT 
        patient_code,
        case_number, 
        ROUND(SUM(co_ins_required), 2) AS co_ins_required,
        ROUND(SUM(self_pay_required), 2) AS self_pay_required
    FROM
        {{ ref('co_ins_self_pay_calculation') }}
    GROUP BY 
        patient_code,
        case_number
),

case_detail AS (
    SELECT 
        cas.guid AS case_index,
        cas.patient_code AS patient_number,
        cas.number AS case_code,
        cas.template_code AS case_template_code,
        cas.location_code AS default_location,
        cas.status_code AS case_status,
        cas.create_datetime AS case_creation_date,
        cas.care_start_date AS start_date,
        cas.care_end_date AS end_date,
        fkad.first_kept_appoint_date AS first_kept_appointment_date, 
        fed.first_evaluation_date,
        vd.latest_visit_date,
        vd.next_visit_date,
        discharge.discharge_date,
        cas.discharge_reason_code,
        dis.name AS discharge_reason_description,
        cas.type_code AS case_type_code,
        typ.name AS case_type_description,
        cas.reason_code AS case_reason_code,
        reas.name AS case_reason_description,
        casi.case_speciality_code AS case_specialty,
        stat.name AS case_status_description,
        cas.marketing_referral_category_code AS marketing_reference_category_code,
        mrc.name AS marketing_reference_category_description,
        CASE 
            WHEN vis.note_type LIKE '%initial eval%'
            THEN vis.treating_provider_code
        END AS evaluation_provider_code,
        cas.key_provider_code,
        cas.treating_provider_code,
        cas.supervising_provider_code,
        CASE 
            WHEN vis.note_type LIKE '%discharge%'
            THEN vis.treating_provider_code
        END AS discharge_provider_code,
        cas.billing_referral_code AS referring_provider_code, 
        ref.group_code AS referring_provider_group_code,
        refg.name AS referring_provider_group_description,
        ins.code AS primary_insurance_code,
        ins.financial_class_code,
        inssec.code AS secondary_insurance_code,
        inssec.financial_class_code AS secondary_financial_class,
        cas.diagnosis_1_code AS primary_diagnosis_code,
        cas.diagnosis_2_code AS diagnosis_code_2,
        cas.diagnosis_3_code AS diagnosis_code_3,
        cas.injury_date AS date_of_injury,
        cas.surgery_date AS date_of_surgery,
        CASE 
            WHEN cas.surgery_date IS NOT NULL 
            THEN 1 ELSE 0 
        END AS has_surgery,
        pmh.is_smoker AS active_smoker,
        pmh.chronic_pain_or_injury,
        pmh.is_depression AS depression,
        pmh.is_using_mobility_equipment AS equipment_used,
        pmh.is_living_alone AS living_alone,
        pmh.is_osteoarthritis AS osteoarthritis,
        pmh.is_osteoporosis AS osteoporosis,
        pmh.medical_history_date,
        pmh.medical_history_type,
        pocv.active_poc_total AS total_planned_visits,
        pocv.active_poc_used AS used_planned_visits,
        pocv.active_poc_remaining AS remaining_planned_visits,
        pocv.active_poc_frequency,
        pocv.active_poc_frequency_type_code,
        planofcarevisitsnotsched.planofcarevisitsnotsched as plan_of_care_visits_not_sched,
        pocse.plan_of_care_start_date,
        pocse.plan_of_care_end_date,
        auth.allowed AS authorized_total_visits,
        auth.used AS used_authorized_visits,
        auth.remaining AS remaining_authorized_visits,
        prov.total_treating_providers,
        prov.key_provider_visits,
        vd.total_actual_visits,
        vd.total_scheduled_visits,
        casi.odg_benchmark,
        casi.is_date_of_injury_required as is_date_of_injury_required,
        CASE 
            WHEN total_scheduled_visits = 0 
            THEN NULL
            ELSE (total_actual_visits/total_scheduled_visits*100)
        END AS occurrence_rate,
        wv.unique_weekly_visits,
        ledg.copay_required,
        payRequired.co_Ins_Required,
        payRequired.self_Pay_Required,
        ledg.insurance_charges_billed,
        ledg.expected_insurance_charges,
        ledg.paid_insurance_charges,
        ledg.insurance_adjusted_by_billed,
        ledg.insurance_adjusted_by_expected,
        ledg.patient_charges_billed,
        ledg.expected_patient_charges,
        ledg.paid_patient_charges,
        ledg.patient_adjusted_by_billed,
        ledg.patient_adjusted_by_expected,
        ledg.case_ledger_balance,
        ledg.insurance_balance,
        ledg.patient_balance,
        ledg.total_units,
        ledg.units_woxcodes_total,
        ledg.core_units,
        ledg.core_units_wox_codes_total,
        CASE 
            WHEN cas.care_end_date BETWEEN {{Beginning_Of_4_Weeks_Ago}} AND {{End_Of_Last_Week}} 
            THEN 1 
            ELSE 0
        END AS discharged_in_last_4_weeks_flag,
        CASE 
            WHEN DATEDIFF(DAY, TO_DATE(latest_visit_date), CURRENT_DATE()) < 30 AND cas.status_code = 'ACTIV' 
            THEN 1 
            ELSE 0
        END AS active_patient_flag,
        CASE
            WHEN cas.status_code IN ('DISCH', 'ACTIV')
                AND DATEDIFF(day, TO_DATE(cas.create_datetime), TO_DATE(fed.first_evaluation_date)) >= 0
            THEN IFNULL(cs.weekday_sum, 0)
            ELSE NULL
        END AS ie_lag,
        CASE 
            WHEN cas.status_code IN ('DISCH', 'ACTIV')
                AND DATEDIFF(day, TO_DATE(cas.create_datetime), TO_DATE(fed.first_evaluation_date)) >= 0 
                AND IFNULL(cs.weekday_sum, 0) <= 2
            THEN 1 
            ELSE 0
        END AS ie_lag_under_3_flag,
        CASE 
            WHEN cas.status_code IN ('DISCH', 'ACTIV')
                AND DATEDIFF(day, TO_DATE(cas.create_datetime), TO_DATE(fed.first_evaluation_date)) >= 0 
                AND IFNULL(cs.weekday_sum, 0) BETWEEN 3 AND 5
            THEN 1 
            ELSE 0
        END AS ie_lag_3_to_5_flag,
        CASE 
            WHEN cas.status_code IN ('DISCH', 'ACTIV')
                AND DATEDIFF(day, TO_DATE(cas.create_datetime), TO_DATE(fed.first_evaluation_date)) >= 0 
                AND IFNULL(cs.weekday_sum, 0) >= 6
            THEN 1 
            ELSE 0
        END AS ie_lag_6_or_more_flag
    FROM
        {{ ref('rtp_ft_case')}} cas
    LEFT JOIN
        {{ ref('rtp_dm_discharge_reason')}} dis ON cas.discharge_reason_code = dis.code
    LEFT JOIN
        {{ ref('rtp_dm_case_reason')}} reas ON cas.reason_code = reas.code AND reas.type_code = cas.type_code
    LEFT JOIN
        {{ ref('rtp_dm_case_type')}} typ ON cas.type_code = typ.code AND cas.discipline_code = typ.discipline_code
    LEFT JOIN 
        {{ ref('rtp_dm_case_status')}} stat ON cas.status_code = stat.code
    LEFT JOIN
        {{ ref('rtp_dm_marketing_referral_category')}} mrc ON cas.marketing_referral_category_code = mrc.code
    LEFT JOIN
        {{ ref('rtp_dm_patient')}} pat ON cas.patient_code = pat.code
    LEFT JOIN
        {{ ref('rtp_ft_case_i00255')}} casi ON cas.guid = casi.guid
    LEFT JOIN 
        {{ ref('rtp_ft_visit')}} vis ON cas.patient_code = vis.patient_code AND cas.number = vis.case_number AND cas.template_code = vis.template_code
    LEFT JOIN 
        {{ ref('rtp_dm_referral')}} ref ON pat.referral_code = ref.code
    LEFT JOIN 
        {{ ref('rtp_dm_referral_group')}} refg ON ref.group_code = refg.code
    LEFT JOIN 
        {{ ref('rtp_lk_case_payor')}} cp ON cas.guid = cp.case_guid
    LEFT JOIN 
        {{ ref('rtp_ft_patient_insurance')}} patprim ON cp.primary_insurance_guid = patprim.guid
    LEFT JOIN 
        {{ ref('rtp_dm_insurance')}} ins ON patprim.insurance_code = ins.code
    LEFT JOIN 
        {{ ref('rtp_ft_patient_insurance')}} patsec ON cp.secondary_insurance_guid = patsec.guid
    LEFT JOIN 
        {{ ref('rtp_dm_insurance')}} inssec ON patsec.insurance_code = inssec.code
    LEFT JOIN
        rtp_ft_past_medical_history pmh ON cas.patient_code = pmh.patient_code AND (cas.number = pmh.case_number OR pmh.case_number IS NULL)
    LEFT JOIN
        first_evaluation_date fed ON fed.patient_code = cas.patient_code AND fed.case_number = cas.number
    LEFT JOIN 
        calendar_sums cs ON cas.create_datetime = cs.create_datetime AND fed.first_evaluation_date = cs.first_evaluation_date
    LEFT JOIN 
        rtp_ft_authorization auth ON cas.patient_code = auth.patient_code AND cas.number = auth.case_number
    LEFT JOIN
        first_kept_appoint_date fkad ON fkad.patient_code = cas.patient_code AND fkad.case_number = cas.number
    LEFT JOIN
        visit_dates vd ON vd.patient_code = cas.patient_code AND vd.case_number = cas.number
    LEFT JOIN 
        providers prov ON prov.case_number = cas.number AND prov.patient_code = cas.patient_code
    LEFT JOIN
        plan_of_care_visits pocv ON pocv.patient_code = cas.patient_code AND pocv.case_number = cas.number
    LEFT JOIN
        plan_of_care_start_and_end pocse ON pocse.guid = cas.guid 
    LEFT JOIN
        weekly_visits wv ON wv.patient_code = cas.patient_code AND wv.case_number = cas.number
    LEFT JOIN
        ledger ledg ON ledg.case_guid = cas.guid 
    LEFT JOIN 
        dischargeDate discharge ON discharge.PATIENT_CODE = cas.PATIENT_CODE AND discharge.CASE_NUMBER = cas.NUMBER
    LEFT JOIN 
        planOfCareVisitsNotSched on PlanOfCareVisitsNotSched.patient = cas.patient_code and PlanOfCareVisitsNotSched.case_code = cas.number
    LEFT JOIN coInsSelfPayCalculation payRequired on CAS.PATIENT_CODE = payRequired.PATIENT_CODE and CAS.NUMBER = payRequired.CASE_NUMBER
    WHERE 
        cas.create_datetime BETWEEN {{Start_Date}} AND {{End_Date}}
        AND cas.patient_code NOT IN ('0000000')
        )
    
SELECT * FROM case_detail