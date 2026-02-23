{{ config(alias='CASE_DATA') }}

WITH rtp_ft_appointment AS (
    SELECT
        PATIENT_CODE,
        CASE_NUMBER,
        MAX(CASE WHEN is_history_record = false AND status_code IN ('O', 'I') THEN datetime::date END) AS LATEST_VISIT_DATE,
        SUM(CASE WHEN is_history_record = false AND status_code IN ('I', 'O') THEN 1 ELSE 0 END) AS TOTAL_REAL_VISITS,
        SUM(CASE WHEN is_history_record = false THEN 1 ELSE 0 END) AS TOTAL_SCHEDULED_VISITS,
        MIN(CASE WHEN is_history_record = false AND status_code IS NULL THEN datetime::date END) AS NEXT_VISIT_DATE
    FROM 
        {{ ref('rtp_ft_appointment') }}
    WHERE TYPE_CODE <> 'HOLD'
    GROUP BY PATIENT_CODE, CASE_NUMBER
),

org_outcomes_system_episodes AS (
    SELECT  
        CASEINDEX AS GUID,
        EPISODEID AS EPISODE_ID,
        INTAKESCORE,
        LATESTSTATUSSCORE
    FROM
    {{ ref('org_outcomes_system_episodes') }}
),

group_outcomes_system_records AS (
    SELECT 
        ID,
        GUID,
        PATIENT_CODE,
        CREATE_USER_CODE,
        CREATE_DATETIME,
        DATETIME,
        SURVEY_START_DATETIME,
        SURVEY_COMPLETE_DATETIME,
        ASSESSMENT_1_CAPTION,
        SCORE_SUMMARIES_1_GUID,
        ASSESSMENT_2_CAPTION,
        CASE_NUMBER,
        EPISODE_ID,
        REPORT_TYPE,
        REPORT_ID,
        DESCRIPTION,
        SCORE_SUMMARIES_2_GUID,
        ASSESSMENT_3_CAPTION,
        SCORE_SUMMARIES_3_GUID,
        MINIMALLY_CLINICALLY_IMPORTANT_IMPROVEMENT,
        MINIMAL_DETECTABLE_CHANGE,
        AVERAGE_SATISFACTION_SCORE,
        RISK_ADJUSTED_STATISTICAL_SCORE,
        PROVIDER_CODE,
        LOCATION_CODE,
        OWNER_USER_CODE,
        PHYSICAL_SCORE_CHANGE,
        DISCHARGE_SCORE,
        VISITS_PER_EPISODE,
        EPISODE_DURATION,
        ROW_NUMBER() OVER(PARTITION BY PATIENT_CODE, EPISODE_ID, CASE_NUMBER ORDER BY SURVEY_START_DATETIME DESC) AS row_num
    FROM {{ ref('rtp_ft_outcomes_system') }}
    WHERE ASSESSMENT_1_CAPTION IS NOT NULL
),

cleaned_up_outcomes_system_data AS (
    SELECT 
        *
    FROM
        group_outcomes_system_records
    WHERE row_num = 1
),

survey_num AS (
    SELECT 
        EPISODE_ID, 
        MINIMALLY_CLINICALLY_IMPORTANT_IMPROVEMENT, 
        MINIMAL_DETECTABLE_CHANGE, 
        VISITS_PER_EPISODE, 
        RISK_ADJUSTED_STATISTICAL_SCORE, 
        ROW_NUMBER() OVER(PARTITION BY EPISODE_ID ORDER BY REPORT_ID ASC) AS SURVEYNUM
    FROM {{ ref('rtp_ft_outcomes_system') }}
),

LATEST_OUTCOMES_SYSTEM_RECORD AS (
    SELECT 
        PATIENT_CODE,
        CASE_NUMBER,
        EPISODE_ID,
        MAX(SURVEY_COMPLETE_DATETIME) AS LATEST 
    FROM {{ ref('rtp_ft_outcomes_system') }}
    WHERE REPORT_TYPE!='DISCHARGE' 
    GROUP BY PATIENT_CODE,CASE_NUMBER,EPISODE_ID
),

GOAL_OUTCOMES_SYSTEM_SCORE AS (
    SELECT 
        GUID,
        MAX(ROW_NUMBER) AS LAST_ROW_NUMBER 
    FROM 
        {{ ref('rtp_ft_outcomes_system_score_summaries') }} 
    GROUP BY GUID
),

GOAL AS (
    SELECT 
        f.GUID,
        f.PATIENT_CODE,
        f.LOCATION_CODE,
        f.CASE_NUMBER,
        f.EPISODE_ID,
        f.REPORT_TYPE,
        INTAKE_SCORING.STATUS AS OUTCOMES_SYSTEM_INITIAL,
        GOAL_SCORING.STATUS AS OUTCOMES_SYSTEM_GOAL,
        LATEST_SCORING.STATUS AS OUTCOMES_SYSTEM_LATEST,
        f.MINIMALLY_CLINICALLY_IMPORTANT_IMPROVEMENT 
    FROM {{ ref('rtp_ft_outcomes_system') }} f
    INNER JOIN LATEST_OUTCOMES_SYSTEM_RECORD l ON (F.SURVEY_COMPLETE_DATETIME=l.LATEST AND F.PATIENT_CODE=l.PATIENT_CODE AND F.CASE_NUMBER=l.CASE_NUMBER AND F.EPISODE_ID=l.EPISODE_ID)
    LEFT OUTER JOIN {{ ref('rtp_ft_outcomes_system_score_summaries') }}  INTAKE_SCORING ON F.SCORE_SUMMARIES_1_GUID=INTAKE_SCORING.GUID AND INTAKE_SCORING.ROW_NUMBER=0
    LEFT OUTER JOIN GOAL_OUTCOMES_SYSTEM_SCORE GOAL_SCORING_ORDER ON F.SCORE_SUMMARIES_1_GUID=GOAL_SCORING_ORDER.GUID
    LEFT OUTER JOIN {{ ref('rtp_ft_outcomes_system_score_summaries') }}  GOAL_SCORING ON F.SCORE_SUMMARIES_1_GUID=GOAL_SCORING.GUID AND GOAL_SCORING.ROW_NUMBER=GOAL_SCORING_ORDER.LAST_ROW_NUMBER
    LEFT OUTER JOIN {{ ref('rtp_ft_outcomes_system_score_summaries') }}  LATEST_SCORING ON F.SCORE_SUMMARIES_1_GUID=LATEST_SCORING.GUID AND LATEST_SCORING.ROW_NUMBER=GOAL_SCORING_ORDER.LAST_ROW_NUMBER-1 AND LATEST_SCORING.TITLE != 'INTAKE SCORE'
    ORDER BY f.PATIENT_CODE, f.CASE_NUMBER, f.EPISODE_ID ASC
),

rtp_ft_visit_note_type AS (
    SELECT *
    FROM 
        (SELECT 
            PATIENT_CODE, 
            CASE_NUMBER, 
            TREATING_PROVIDER_CODE, 
            ROW_NUMBER() OVER(PARTITION BY PATIENT_CODE, CASE_NUMBER, TREATING_PROVIDER_CODE ORDER BY CREATE_DATETIME ASC) AS ROW_NUM
        FROM {{ ref('rtp_ft_visit')}}
        WHERE NOTE_TYPE LIKE '%Initial Eval%')
    WHERE ROW_NUM = 1
),

rtp_ft_visit_treating_provider_code AS (
    SELECT *
    FROM 
        (SELECT 
            PATIENT_CODE, 
            CASE_NUMBER, 
            TREATING_PROVIDER_CODE, 
            ROW_NUMBER() OVER(PARTITION BY PATIENT_CODE, CASE_NUMBER, TREATING_PROVIDER_CODE ORDER BY CREATE_DATETIME ASC) AS ROW_NUM
        FROM {{ ref('rtp_ft_visit')}}
        WHERE NOTE_TYPE LIKE '%Discharge%')
    WHERE ROW_NUM = 1
),

max_visits AS (	
    SELECT 
        Main.guid, 
        MAX(main.patient_code) AS PatientNumber, 
        MAX(main.CaseNumber) AS CaseNumber,
        MAX(main.PLAN_OF_CARE_START_DATE) AS POC_StartDate_ORIG, 
        IFNULL(MAX(main.PLAN_OF_CARE_START_DATE_Latest),MAX(main.PLAN_OF_CARE_START_DATE)) AS ACTIVE_POC_START_DATE,
        MAX(main.PLAN_OF_CARE_END_DATE) AS POC_EndDate_ORIG, 
        IFNULL(MAX(main.PLAN_OF_CARE_END_DATE_Latest),MAX(main.PLAN_OF_CARE_END_DATE)) AS ACTIVE_POC_END_DATE
    FROM (
            SELECT DISTINCT
            cas.guid, cas.patient_code, cas.number AS CaseNumber, vis.service_datetime,
            vis.active_poc_start_date AS PLAN_OF_CARE_START_DATE,
            LAST_VALUE(vis.active_poc_start_date) OVER (PARTITION BY vis.patient_code, vis.case_number ORDER BY vis.service_datetime) AS PLAN_OF_CARE_START_DATE_Latest,
            vis.active_poc_end_date AS PLAN_OF_CARE_END_DATE,
            LAST_VALUE(vis.active_poc_end_date) OVER (PARTITION BY vis.patient_code, vis.case_number ORDER BY vis.service_datetime) AS PLAN_OF_CARE_END_DATE_Latest,
            FROM {{ ref('rtp_ft_case')}} AS cas
            LEFT JOIN {{ ref('rtp_ft_visit')}} AS vis
            ON cas.patient_code = vis.patient_code AND cas.number = vis.case_number AND vis.parent_guid IS NULL
        ) AS main
    GROUP BY main.guid
),

providers AS (
    SELECT 
        v.patient_code,
        v.case_number,
        COUNT(DISTINCT(v.treating_provider_code)) AS TotalTreatingProviders,
        COUNT(DISTINCT(CASE WHEN v.treating_provider_code = c.key_provider_code THEN v.guid END)) AS KeyProviderVisits
    FROM {{ ref('rtp_ft_visit')}} v
    LEFT JOIN {{ ref('rtp_ft_case')}} c ON v.patient_code = c.patient_code
                            AND v.case_number = c.number
    WHERE is_amended = FALSE AND is_no_visit = FALSE AND note_type NOT IN ('X') AND sign_datetime IS NOT NULL 
    GROUP BY v.patient_code, case_number
),

weekly_visits AS (
    SELECT 
        case_number, 
        patient_code,
        COUNT(DISTINCT(date_trunc('week', rtp_ft_appointment.datetime::DATE + 1)::DATE - 1)) AS UNIQUE_WEEK_VISITS
    FROM {{ ref('rtp_ft_appointment')}}  
    LEFT JOIN {{ ref('rtp_dm_appointment_type')}} ON rtp_ft_appointment.type_code = rtp_dm_appointment_type.code
    WHERE rtp_ft_appointment.is_history_record = FALSE 
        AND rtp_ft_appointment.status_code IN ('I', 'O')
        AND (rtp_dm_appointment_type.limit NOT IN ('NV', 'BLOCK')
        OR rtp_dm_appointment_type.limit IS NULL)
        GROUP BY case_number, patient_code
),

core_units_prefix_array AS (
    SELECT 
        SPLIT(description_2, ' ') AS core_units_prefix
    FROM 
        {{ ref('rtp_dm_custom_table_value')}}
    WHERE CODE = 'CUCEX' AND CUSTOM_TABLE_CODE = 'RPTFL'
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
        THEN ROUND(credit_amount + debit_amount,2) else 0 
        END) AS INSURANCE_CHARGES_BILLED,
    SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE IN ('C', 'T')
            OR IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = TRUE 
        THEN ROUND(credit_amount + debit_amount,2) else 0 
        END) AS INSURANCE_CHARGES_EXPECTED,
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'P' 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount,2) else 0 
        END) AS INSURANCE_PAID_TO_CHAGS,
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'A' 
            AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount,2) else 0 
        END) AS INSURANCE_ADJUSTED_BY_BILLED,  
    -1*SUM(CASE WHEN 
            INSURANCE_BILL_CODE NOT IN ('P','O') 
            AND ENTRY_CODE = 'A' 
            AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false
            AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
            AND APPLY_TO_CHARGE_GUID IS NOT NULL 
        THEN ROUND(credit_amount + debit_amount,2) ELSE 0 
        END) AS INSURANCE_ADJUSTED_BY_EXPECTED,   
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') AND ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount,2) else 0 END) AS PATIENT_CHARGES_BILLED,
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount,2) 
             WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount,2)
             ELSE 0 END)
    ELSE 0 END) AS PATIENT_CHARGES_EXPECTED,
    -1*SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') 
             AND ENTRY_CODE = 'P' 
             AND APPLY_TO_CHARGE_GUID IS NOT NULL 
             THEN ROUND(credit_amount + debit_amount,2) ELSE 0 
        END) AS PATIENT_PAID_TO_CHGS,
    -1*SUM(CASE WHEN 
        INSURANCE_BILL_CODE IN ('P','O') 
        AND ENTRY_CODE = 'A' 
        AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
        AND APPLY_TO_CHARGE_GUID IS NOT NULL 
    THEN ROUND(credit_amount + debit_amount,2) ELSE 0 
    END) AS PATIENT_ADJUSTED_BY_BILLED,
    -1*SUM(CASE WHEN 
        INSURANCE_BILL_CODE IN ('P','O') 
        AND ENTRY_CODE = 'A' 
        AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false
        AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false 
        AND APPLY_TO_CHARGE_GUID IS NOT NULL 
    THEN ROUND(credit_amount + debit_amount,2) ELSE 0 
    END) AS PATIENT_ADJUSTED_BY_EXPECTED,
    SUM(CASE WHEN INSURANCE_BILL_CODE NOT IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount,2)
                WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount,2) 
        ELSE 0 END)
        - (-1*(CASE WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END))
        - (-1* (CASE WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = FALSE AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = FALSE THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END))
    ELSE 0 END) AS INSURANCE_BALANCE,
    SUM(CASE WHEN INSURANCE_BILL_CODE IN ('P','O') THEN (
        CASE WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount,2)
             WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END)
             - (-1 * (CASE WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END))
             - (-1 * (CASE WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = false and IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT = false then ROUND(credit_amount + debit_amount,2) ELSE 0 END))
    ELSE 0 END) AS PATIENT_BALANCE,
    SUM(CASE 
            WHEN ENTRY_CODE IN ('C','T') THEN ROUND(credit_amount + debit_amount,2)
            WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN ROUND(credit_amount + debit_amount,2)
            ELSE 0 
        END)
        - SUM(-1*CASE 
                WHEN ENTRY_CODE = 'P' THEN ROUND(credit_amount + debit_amount,2)
                ELSE 0 
            END)
        - SUM(-1*(CASE 
                WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = FALSE AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT=FALSE THEN ROUND(credit_amount + debit_amount,2) 
                ELSE 0 
            END))
        AS CASE_LEDGER_BALANCE,
    SUM(CASE 
            WHEN ENTRY_CODE = 'T' AND is_copay_transfer = TRUE AND insurance_bill_code = 'P' THEN ROUND(credit_amount + debit_amount,2) ELSE 0 END)
        AS  COPAY_REQUIRED
    FROM {{ ref('ledger_original')}} ledger
    LEFT JOIN {{ ref('rtp_dm_charge_category')}} cat ON ledger.CHARGE_CODE = cat.CODE
    LEFT JOIN core_units_prefix_flatten core on SUBSTRING(ledger.case_number, 1, 2) = core_units_prefix  
    GROUP BY ledger.CASE_GUID
),

ledger_units AS (
    SELECT 
    ledger.patient_code, 
    ledger.case_number,
    SUM(CASE WHEN ENTRY_CODE = 'C' THEN UNITS END) AS UNITS_TOTAL,
    SUM(CASE WHEN CPT_CODE NOT IN ('X7001','X7002','X7003','X7004','X7005') AND ENTRY_CODE = 'C' THEN UNITS ELSE 0 END) AS UNITS_WOXCODES_TOTAL,
    SUM(CASE WHEN (lchg.code IN ('B001', 'B005', 'B004', 'B002', 'B003', 'B009') 
        OR  cat.code='CORE' )
        --AND SUBSTRING(ledger.case_number,1,2) NOT IN ('DT', 'FC', 'MR', 'RT', 'SP', 'TR', 'WC')
        AND core.core_units_prefix is null
        AND ledger.entry_code='C' THEN units ELSE 0 END) 
    AS CORE_UNITS_TOTAL,	
    SUM(CASE WHEN (lchg.code IN ('B001', 'B005', 'B004', 'B002', 'B003', 'B009') 
        OR  cat.code='CORE' )
        AND cpt_code NOT IN ('X7001' , 'X7002' , 'X7003' , 'X7004' , 'X7005' ) 
        --AND SUBSTRING(ledger.case_number,1,2) NOT IN ('DT', 'FC', 'MR', 'RT', 'SP', 'TR', 'WC')
        AND core.core_units_prefix is null
        AND ledger.entry_code='C' THEN units ELSE 0 END) 
    AS CORE_UNITS_WOX_CODES_TOTAL
    FROM {{ ref('rtp_ft_ledger_new')}} ledger
    LEFT JOIN {{ ref('rtp_ft_ledger_charge')}} lchg ON lchg.guid = ledger.ledger_item_guid
    LEFT JOIN {{ ref('rtp_dm_charge_category')}} cat ON lchg.code = cat.CODE
    LEFT JOIN core_units_prefix_flatten core on SUBSTRING(ledger.case_number, 1, 2) = core_units_prefix  
    GROUP BY ledger.patient_code, ledger.case_number
),

-- case_ledger_balance AS (
--     SELECT 
--         CASE_GUID,
--         SUM(CASE 
--             WHEN ENTRY_CODE IN ('C','T') THEN credit_amount + debit_amount
--             WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = TRUE THEN credit_amount + debit_amount 
--             ELSE 0 
--         END)
--         - SUM(-1*CASE 
--                 WHEN ENTRY_CODE = 'P' THEN credit_amount + debit_amount 
--                 ELSE 0 
--             END)
--         - SUM(-1*(CASE 
--                 WHEN ENTRY_CODE = 'A' AND IS_CHARGE_POSTING_VIRTUAL_ADJUSTMENT = FALSE AND IS_PAYMENT_POSTING_VIRTUAL_ADJUSTMENT=FALSE THEN credit_amount + debit_amount 
--                 ELSE 0 
--             END))
--         AS CASE_LEDGER_BALANCE
--     FROM {{ ref('rtp_ft_ledger')}} 
--     GROUP BY CASE_GUID
-- ),

plan_of_care AS (
    SELECT
        tx1.PATIENT_CODE,
        tx1.CASE_NUMBER,
        MAX(tx1.ACTIVE_POC_FREQUENCY) AS ACTIVE_POC_FREQUENCY,
        MAX(tx1.ACTIVE_POC_FREQUENCY_TYPE_CODE) AS ACTIVE_POC_FREQUENCY_TYPE_CODE,
        MAX(tx1.ACTIVE_POC_USED) AS ACTIVE_POC_USED,
        MAX(tx1.ACTIVE_POC_TOTAL) AS ACTIVE_POC_TOTAL,
        MAX(tx1.POC_TOTAL) AS POC_TOTAL,
        MAX(tx1.POC_USED) AS POC_USED
    FROM {{ ref('rtp_ft_visit')}} tx1
    JOIN(
        SELECT
            PATIENT_CODE,
            CASE_NUMBER,
            MAX(SERVICE_DATETIME) AS LAST_SERVICE_DATETIME,
            MAX(CONCAT(SERVICE_DATETIME, SIGN_DATETIME)) AS LAST_SIGN_OFF_DATE,
        FROM {{ ref('rtp_ft_visit')}}
        WHERE (SIGN_DATETIME IS NOT NULL OR (SIGN_DATETIME IS NULL AND NOTE_TYPE IN ('CONVERSION NOTE', 'INITIAL EVALUATION'))) 
                AND NOTE_TYPE NOT IN ('X') 
                AND IS_AMENDED = false
        GROUP BY PATIENT_CODE, CASE_NUMBER) AS tx2 ON tx1.PATIENT_CODE = tx2.PATIENT_CODE 
                                                AND tx1.CASE_NUMBER = tx2.CASE_NUMBER
                                                AND tx1.SERVICE_DATETIME = tx2.LAST_SERVICE_DATETIME
                                                AND (CASE WHEN LAST_SIGN_OFF_DATE IS NOT NULL THEN tx1.SIGN_DATETIME = SUBSTRING(tx2.LAST_SIGN_OFF_DATE,24,23) ELSE 1=1 END)
    WHERE TX1.IS_AMENDED = false
        AND (SIGN_DATETIME IS NOT NULL OR (SIGN_DATETIME IS NULL AND NOTE_TYPE IN ('CONVERSION NOTE', 'INITIAL EVALUATION')))
        AND NOTE_TYPE NOT IN ('X')
    GROUP BY tx1.PATIENT_CODE, tx1.CASE_NUMBER
),

first_kept_appoint_date AS (
    SELECT 
        PATIENT_CODE, 
        CASE_NUMBER, 
        min("DATETIME"::date) AS FIRST_KEPT_APPOINT_DATE
    FROM 
        {{ ref('rtp_ft_appointment')}}
    WHERE 
        IS_HISTORY_RECORD = FALSE AND STATUS_CODE IN ('I','O') 
    GROUP BY 
        PATIENT_CODE, 
        CASE_NUMBER
),

first_evaluation_date AS (
    SELECT 
        PATIENT_CODE, 
        CASE_NUMBER, 
        min(a."DATETIME"::date) AS FIRST_EVALUATION_DATE
    FROM 
        {{ ref('rtp_ft_appointment')}} a
    JOIN 
        {{ ref('rtp_dm_appointment_type')}} t ON a.TYPE_CODE = t.CODE
    WHERE 
        IS_HISTORY_RECORD = FALSE 
        AND t.IS_NEW_PATIENT = TRUE 
        AND STATUS_CODE IN ('I','O') 
    GROUP BY 
        PATIENT_CODE, 
        CASE_NUMBER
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
        IS_SMOKER,
        CASE 
            WHEN IS_CHRONIC_BACK_PAIN = TRUE 
                OR IS_CHRONIC_NECK_PAIN = TRUE 
                OR IS_CLOSED_HEAD_INJURY = TRUE 
            THEN 1 ELSE 0 
        END AS CHRONIC_PAIN_OR_INJURY,
        IS_DEPRESSION,
        IS_USING_MOBILITY_EQUIPMENT ,
        IS_LIVING_ALONE ,
        IS_OSTEOARTHRITIS,
        IS_OSTEOPOROSIS,
        ROW_NUMBER() OVER (
            PARTITION BY PATIENT_CODE
            ORDER BY
                CASE
                    WHEN CASE_NUMBER IS NOT NULL THEN 1
                    ELSE 2
                END,
                DATETIME DESC
        ) AS rank
    FROM {{ ref('rtp_ft_past_medical_history') }}
    )
    WHERE rank = 1 
),

rtp_ft_authorization AS (
    SELECT *
    FROM 
        (SELECT *,
        ROW_NUMBER() OVER (PARTITION BY PATIENT_CODE, CASE_NUMBER ORDER BY CREATE_DATETIME DESC) AS rn
        FROM 
            {{ ref('rtp_ft_authorization') }}
        WHERE  UPPER(STATUS) IN ('ACTIVE', 'PENDING', 'EXPIRED'))
    WHERE RN = 1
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

Latest_Visit_with_Posted_POC AS ( 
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

Pending_Visits AS ( 
SELECT DISTINCT 
rtp_ft_appointment.patient_code, rtp_ft_appointment.case_number, COUNT(rtp_ft_appointment.guid) AS pending_visits FROM {{ ref('rtp_ft_appointment') }} rtp_ft_appointment
JOIN Latest_Visit_with_Posted_POC ON rtp_ft_appointment.patient_code = Latest_Visit_with_Posted_POC.patient_code AND rtp_ft_appointment.case_number = Latest_Visit_with_Posted_POC.case_number 
WHERE (rtp_ft_appointment.status_code = '' OR rtp_ft_appointment.status_code IS NULL) AND rtp_ft_appointment.is_history_record = 'false' AND rtp_ft_appointment.datetime BETWEEN Latest_Visit_with_Posted_POC.active_poc_start_date AND Latest_Visit_with_Posted_POC.active_poc_end_date 
GROUP BY rtp_ft_appointment.patient_code, rtp_ft_appointment.case_number HAVING COUNT(rtp_ft_appointment.guid) > 0 
),

PlanOfCareVisitsNotSched AS ( 
     SELECT DISTINCT 
        rtp_ft_case.patient_code as patient, 
        rtp_ft_case.number as case_code,
        SUM(Latest_Visit_with_Posted_POC.active_poc_total) AS active_poc_total,
        SUM(Latest_Visit_with_Posted_POC.active_poc_used) AS active_poc_used,
        SUM(Latest_Visit_with_Posted_POC.active_poc_total - Latest_Visit_with_Posted_POC.active_poc_used) AS remaining_poc,
        SUM(CASE WHEN (Latest_Visit_with_Posted_POC.active_poc_total - Latest_Visit_with_Posted_POC.active_poc_used) IS NOT NULL THEN (Latest_Visit_with_Posted_POC.active_poc_total - Latest_Visit_with_Posted_POC.active_poc_used) ELSE 0 END) - SUM(CASE WHEN Pending_Visits.pending_visits IS NOT NULL THEN Pending_Visits.pending_visits ELSE 0 END) AS PlanOfCareVisitsNotSched
    FROM {{ ref('rtp_ft_case') }} rtp_ft_case
    LEFT OUTER JOIN Pending_Visits ON rtp_ft_case.number = Pending_Visits.case_number AND rtp_ft_case.patient_code = Pending_Visits.patient_code 
    LEFT OUTER JOIN {{ ref('rtp_dm_location') }} rtp_dm_location ON rtp_ft_case.location_code = rtp_dm_location.code 
    LEFT OUTER JOIN Latest_Visit_with_Posted_POC ON rtp_ft_case.patient_code = Latest_Visit_with_Posted_POC.patient_code AND rtp_ft_case.number = Latest_Visit_with_Posted_POC.case_number 
    GROUP BY rtp_ft_case.patient_code, rtp_ft_case.number HAVING SUM(Latest_Visit_with_Posted_POC.active_poc_total) > 0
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

main AS (
    SELECT 
        EPS.EPISODE_ID, 
        EPS.ASSESSMENT_1_CAPTION AS ASSESSMENT_SECTION, 
        G.OUTCOMES_SYSTEM_GOAL AS GOAL, 
        E.INTAKESCORE AS INTAKE, 
        E.LATESTSTATUSSCORE AS LATEST_STATUS_SCORE, 
        CAS.ID,
        CAS.GUID,
        CAS.PATIENT_CODE,
        CAS.NUMBER,
        CAS.DESCRIPTION,
        CAS.DISCIPLINE_CODE,
        CAS.LOCATION_CODE,
        CAS.CARE_START_DATE,
        CAS.CARE_END_DATE,
        CAS.CREATE_USER_CODE,
        CAS.CREATE_DATETIME,
        CAS.TREATING_PROVIDER_CODE,
        CAS.KEY_PROVIDER_CODE,
        CAS.BILLING_PROVIDER_CODE,
        CAS.SUPERVISING_PROVIDER_CODE,
        V2.TREATING_PROVIDER_CODE AS DISCHARGE_PROVIDER_CODE,
        REF.GROUP_CODE AS REFERRING_PROVIDER_GRP_CODE,
        RG.NAME AS REFERRING_PROVIDER_GRP_DESC,
        INS.CODE AS PRIMARY_INS_CODE,
        INS.FINANCIAL_CLASS_CODE AS PRIMARY_FINANCIAL_CLASS,
        SEDINS.CODE AS SECONDARY_INS_CODE,
        SEDINS.FINANCIAL_CLASS_CODE AS SECONDARY_FINANCIAL_CLASS,
        CAS.STATUS_CODE,
        S.NAME AS CASE_STATUS_DESCRIPTION,
        CAS.TYPE_CODE,
        EVAL.FIRST_EVALUATION_DATE,
        KEPT.FIRST_KEPT_APPOINT_DATE,
        T.NAME AS CASE_TYPE_DESCRIPTION,
        CAS.REASON_CODE,
        R.NAME AS CASE_REASON_DESCRIPTION,
        CASI.CASE_SPECIALITY_CODE,
        CAS.BILLING_REFERRAL_CODE,
        CAS.HOLD_UNTIL_DATE,
        REFERRAL.NAME AS MARKETING_REFERRAL_CATEGORY_DESC,
        CAS.MARKETING_REFERRAL_CATEGORY_CODE AS MARKETING_REFERRAL_CATEGORY_CODE,
        V.TREATING_PROVIDER_CODE AS EVAL_PROVIDER_CODE,
        CAS.DISCHARGE_REASON_CODE,
        D.NAME AS DISCHARGE_REASON_DESCRIPTION,
        CAS.INJURY_DATE,
        CAS.DIAGNOSIS_1_CODE ,
        CAS.DIAGNOSIS_2_CODE,
        CAS.DIAGNOSIS_3_CODE,
        CAS.DIAGNOSIS_4_CODE,
        CAS.DIAGNOSIS_5_CODE,
        CAS.DIAGNOSIS_6_CODE,
        CAS.DIAGNOSIS_7_CODE,
        CAS.DIAGNOSIS_8_CODE,
        CAS.DIAGNOSIS_9_CODE,
        CAS.DIAGNOSIS_10_CODE,
        CAS.DIAGNOSIS_11_CODE,
        CAS.DIAGNOSIS_12_CODE,
        CAS.TEMPLATE_CODE,
        CAS.CONVERSION_POC_FREQUENCY,
        CAS.CONVERSION_POC_FREQUENCY_TYPE_CODE,
        CAS.CONVERSION_POC_DURATION,
        CAS.SURGERY_DATE,
        CASE WHEN CAS.SURGERY_DATE IS NOT NULL THEN 1 ELSE 0 END AS HAS_SURGERY,
        MED.IS_SMOKER AS ACTIVE_SMOKER,
        MED.CHRONIC_PAIN_OR_INJURY AS CHRONIC_INJURY,
        MED.IS_DEPRESSION AS DEPRESSION,
        MED.IS_USING_MOBILITY_EQUIPMENT AS EQUIPMENT_USED,
        MED.IS_LIVING_ALONE AS LIVING_ALONE,
        MED.IS_OSTEOARTHRITIS AS OSTEOARTHRITIS,
        MED.IS_OSTEOPOROSIS AS OSTEOPOROSIS,
        MED.MEDICAL_HISTORY_DATE,
        MED.MEDICAL_HISTORY_TYPE,
        PLAN.ACTIVE_POC_FREQUENCY,
        PLAN.ACTIVE_POC_FREQUENCY_TYPE_CODE,
        PLAN.POC_TOTAL AS PLAN_OF_CARE_TOTAL_VISITS,
        PLAN.ACTIVE_POC_USED AS PLAN_OF_CARE_USED_VISITS,
        AUT.ALLOWED AS AUTHORIZED_TOTAL_VISITS,
        AUT.USED AS AUTHORIZED_VISITS_USED,
        AUT.REMAINING AS AUTHORIZED_VISITS_REM,
        P.TotalTreatingProviders AS TOTAL_TREATING_PROVIDERS,
        P.KeyProviderVisits AS KEY_PROVIDER_VISITS,
        (PLAN.ACTIVE_POC_TOTAL - PLAN.ACTIVE_POC_USED) AS PLAN_OF_CARE_REMAINING_VISITS,
        PLANOFCAREVISITSNOTSCHED.PLANOFCAREVISITSNOTSCHED AS PLAN_OF_CARE_VISITS_NOT_SCHED,
        VISIT.ACTIVE_POC_START_DATE AS PLAN_OF_CARE_START_DATE,
        VISIT.ACTIVE_POC_END_DATE AS PLAN_OF_CARE_END_DATE,
        CAS.CONVERSION_PREVIOUS_VISITS,
        CASE WHEN CAS.CARE_END_DATE IS NOT NULL OR DATEDIFF(DD,APP.LATEST_VISIT_DATE,CAST(GETDATE() AS DATE)) > 60 THEN 'CLOSED' ELSE 'OPEN' END AS CASE_CLOSED, 
        LOC.NAME AS LOCATION_NAME, 
        L.TERRITORY AS LOCATION_TERRITORY, 
        L.REGION AS LOCATION_REGION, 
        LOC.STATE_CODE AS STATE_CODE, 
        (CASE WHEN UPPER(L.REGION) LIKE '% PEDS' THEN TRUE 
        ELSE FALSE
        END) AS IS_PEDS,
        CASE WHEN l.is_advanced_behavior_analysis = TRUE OR LEFT(cas.number,2) = 'AB' THEN TRUE ELSE FALSE END AS Is_ABA,
        CASE WHEN l.is_early_intervention = TRUE OR LEFT(cas.number,2) IN ('EI','ES','EW') THEN TRUE ELSE FALSE END AS Is_EI,
        PAT.SEX_CODE, 
        PAT.NAME AS PATIENT_NAME, 
        PAT.BIRTH_DATE,
        IFNULL(APP.TOTAL_REAL_VISITS,0) AS TOTAL_REAL_VISITS,
        APP.LATEST_VISIT_DATE,
        APP.NEXT_VISIT_DATE,
        DIS.DISCHARGE_DATE,
        APP.TOTAL_SCHEDULED_VISITS,
        CASI.ODG_BENCHMARK,
        CASI.IS_DATE_OF_INJURY_REQUIRED AS IS_DATE_OF_INJURY_REQUIRED ,
        ROUND(
            CASE
                WHEN APP.TOTAL_SCHEDULED_VISITS = 0 THEN 0
                ELSE APP.TOTAL_REAL_VISITS / APP.TOTAL_SCHEDULED_VISITS * 100
            END, 2) AS OCCURRED_RATE,
        W.UNIQUE_WEEK_VISITS AS UNIQUE_WEEK_VISITS, 
        payRequired.co_Ins_Required,
        payRequired.self_Pay_Required,
        ROUND(LEDGER.INSURANCE_CHARGES_BILLED,2) AS INSURANCE_CHARGES_BILLED,
        ROUND(LEDGER.INSURANCE_CHARGES_EXPECTED,2) AS INSURANCE_CHARGES_EXPECTED,
        ROUND(LEDGER.INSURANCE_PAID_TO_CHAGS,2) AS INSURANCE_PAID_TO_CHAGS,
        ROUND(LEDGER.INSURANCE_ADJUSTED_BY_BILLED,2) AS INSURANCE_ADJUSTED_BY_BILLED,
        ROUND(LEDGER.INSURANCE_ADJUSTED_BY_EXPECTED,2) AS INSURANCE_ADJUSTED_BY_EXPECTED,
        ROUND(LEDGER.PATIENT_CHARGES_BILLED,2) AS PATIENT_CHARGES_BILLED,
        ROUND(LEDGER.PATIENT_CHARGES_EXPECTED,2) AS PATIENT_CHARGES_EXPECTED,
        ROUND(LEDGER.PATIENT_PAID_TO_CHGS,2) AS PATIENT_PAID_TO_CHGS,
        ROUND(LEDGER.PATIENT_ADJUSTED_BY_BILLED,2) AS PATIENT_ADJUSTED_BY_BILLED,
        ROUND(LEDGER.PATIENT_ADJUSTED_BY_EXPECTED,2) AS PATIENT_ADJUSTED_BY_EXPECTED,
        ROUND(LEDGER.INSURANCE_BALANCE,2) AS INSURANCE_BALANCE,
        ROUND(LEDGER.PATIENT_BALANCE,2) AS PATIENT_BALANCE,
        ROUND(LEDGER.COPAY_REQUIRED,2) AS COPAY_REQUIRED,
        LEDGER_UNITS.UNITS_TOTAL,
        LEDGER_UNITS.UNITS_WOXCODES_TOTAL,
        LEDGER_UNITS.CORE_UNITS_TOTAL,
        LEDGER_UNITS.CORE_UNITS_WOX_CODES_TOTAL,
        ROUND(LEDGER.CASE_LEDGER_BALANCE,2) AS CASE_LEDGER_BALANCE,
        ROW_NUMBER() OVER(PARTITION BY CAS.PATIENT_CODE, CAS.NUMBER ORDER BY EPS.EPISODE_ID ASC) AS EPISODE_ORDER
    FROM {{ ref('rtp_ft_case') }}  AS CAS
        LEFT JOIN cleaned_up_outcomes_system_data EPS ON CAS.PATIENT_CODE = EPS.PATIENT_CODE AND CAS.NUMBER = EPS.CASE_NUMBER
        LEFT JOIN {{ ref('rtp_dm_location') }} LOC ON CAS.LOCATION_CODE = LOC.CODE
        LEFT JOIN {{ ref('rtp_dm_marketing_referral_category')}} REFERRAL ON CAS.MARKETING_REFERRAL_CATEGORY_CODE = REFERRAL.CODE
        LEFT JOIN {{ ref('rtp_dm_patient') }} PAT ON CAS.PATIENT_CODE = PAT.CODE
        LEFT JOIN rtp_ft_appointment APP ON CAS.PATIENT_CODE = APP.PATIENT_CODE AND CAS.NUMBER=APP.CASE_NUMBER
        LEFT JOIN GOAL G ON CAS.PATIENT_CODE = G.PATIENT_CODE AND CAS.NUMBER = G.CASE_NUMBER AND G.EPISODE_ID = EPS.EPISODE_ID
        LEFT JOIN org_outcomes_system_episodes E ON CAS.GUID = E.GUID and E.EPISODE_ID = EPS.EPISODE_ID
        LEFT JOIN {{ ref('rtp_dm_location_i00255') }} L ON L.CODE = CAS.LOCATION_CODE
        LEFT JOIN {{ ref('rtp_dm_discharge_reason')}} D ON CAS.DISCHARGE_REASON_CODE = D.CODE     
        LEFT JOIN {{ ref('rtp_dm_case_type')}} T ON CAS.TYPE_CODE = T.CODE AND CAS.DISCIPLINE_CODE = T.DISCIPLINE_CODE
        LEFT JOIN {{ ref('rtp_dm_case_reason')}} R ON CAS.REASON_CODE = R.CODE AND CAS.TYPE_CODE = R.TYPE_CODE
        LEFT JOIN {{ ref('rtp_dm_case_status')}} S ON CAS.STATUS_CODE = S.CODE
        LEFT JOIN rtp_ft_visit_note_type V ON CAS.PATIENT_CODE = V.PATIENT_CODE AND CAS.NUMBER = V.CASE_NUMBER
        LEFT JOIN rtp_ft_visit_treating_provider_code V2 ON CAS.PATIENT_CODE = V2.PATIENT_CODE AND CAS.NUMBER = V2.CASE_NUMBER
        LEFT JOIN max_visits VISIT ON CAS.GUID = VISIT.GUID
        LEFT JOIN {{ ref('rtp_dm_referral') }} REF ON PAT.REFERRAL_CODE = REF.CODE
        LEFT JOIN {{ ref('rtp_dm_referral_group') }} RG ON REF.GROUP_CODE = RG.CODE
        LEFT JOIN {{ ref('rtp_lk_case_payor') }} PAYOR ON CAS.guid = PAYOR.case_guid
        LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} PINS ON PAYOR.primary_insurance_guid = PINS.guid
        LEFT JOIN {{ ref('rtp_dm_insurance') }} INS ON PINS.insurance_code = INS.code
        LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} PAINS ON PAYOR.secondary_insurance_guid = PAINS.guid
        LEFT JOIN {{ ref('rtp_dm_insurance') }} SEDINS ON PAINS.insurance_code = SEDINS.code
        -- LEFT JOIN rtp_ft_past_medical_history_latest PAST ON CAS.PATIENT_CODE = PAST.PATIENT_CODE AND (CAS.NUMBER = PAST.CASE_NUMBER OR (PAST.CASE_NUMBER IS NULL AND PAST.rn = 1))
        LEFT JOIN rtp_ft_past_medical_history MED ON CAS.PATIENT_CODE = MED.PATIENT_CODE AND (CAS.NUMBER = MED.CASE_NUMBER OR MED.CASE_NUMBER IS NULL)
        LEFT JOIN plan_of_care PLAN ON CAS.PATIENT_CODE = PLAN.PATIENT_CODE AND CAS.NUMBER = PLAN.CASE_NUMBER
        LEFT JOIN rtp_ft_authorization AUT ON CAS.PATIENT_CODE = AUT.PATIENT_CODE AND CAS.NUMBER = AUT.CASE_NUMBER
        LEFT JOIN {{ ref('rtp_ft_case_i00255') }} CASI ON CAS.GUID = CASI.GUID 
        LEFT JOIN providers P on CAS.PATIENT_CODE = P.PATIENT_CODE AND CAS.NUMBER = P.CASE_NUMBER
        LEFT JOIN weekly_visits W ON CAS.PATIENT_CODE = W.PATIENT_CODE AND CAS.NUMBER = W.CASE_NUMBER
        LEFT JOIN ledger LEDGER ON LEDGER.CASE_GUID = CAS.GUID
        LEFT JOIN ledger_units ON LEDGER_UNITS.PATIENT_CODE = CAS.PATIENT_CODE AND LEDGER_UNITS.CASE_NUMBER = CAS.NUMBER
        LEFT JOIN first_evaluation_date EVAL ON CAS.PATIENT_CODE = EVAL.PATIENT_CODE AND CAS.NUMBER = EVAL.CASE_NUMBER
        LEFT JOIN first_kept_appoint_date KEPT ON CAS.PATIENT_CODE = KEPT.PATIENT_CODE AND CAS.NUMBER = KEPT.CASE_NUMBER
        LEFT JOIN dischargeDate DIS ON DIS.PATIENT_CODE = CAS.PATIENT_CODE AND DIS.CASE_NUMBER = CAS.NUMBER
        LEFT JOIN PlanOfCareVisitsNotSched on PlanOfCareVisitsNotSched.PATIENT = CAS.PATIENT_CODE and PlanOfCareVisitsNotSched.CASE_CODE = CAS.number
        LEFT JOIN coInsSelfPayCalculation payRequired on CAS.PATIENT_CODE = payRequired.PATIENT_CODE and CAS.NUMBER = payRequired.CASE_NUMBER
    WHERE COALESCE(LEFT(CAS.NUMBER,2),'') NOT IN ('AC','AT', 'FA', 'IS', 'MR', 'MS', 'RT', 'SM', 'ST', 'WE')   
    
),

transform_data AS (
    SELECT  
        m.*,
        s.MINIMALLY_CLINICALLY_IMPORTANT_IMPROVEMENT,
        s.MINIMAL_DETECTABLE_CHANGE,
        s.VISITS_PER_EPISODE,
        s.RISK_ADJUSTED_STATISTICAL_SCORE
    FROM MAIN m
    LEFT JOIN survey_num s ON s.EPISODE_ID = m.EPISODE_ID AND s.SURVEYNUM = 1
    WHERE m.EPISODE_ORDER = 1
)

SELECT * FROM transform_data
