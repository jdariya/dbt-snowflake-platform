{{ config(alias='SCHEDULER') }}

-- with abaEIList as (
--     SELECT cust.CODE AS LOCATION_CODE
--     FROM 
--         {{ ref('rtp_dm_custom_table_value') }} AS cust 
--     WHERE cust.CUSTOM_TABLE_CODE = 'GLREG' AND cust.FILTER IN ('ABA','EI')
-- ),

with vars AS (
    SELECT
        CURRENT_DATE()::DATE AS REPORT_DATE,
        7 AS START_DAY_VALUE, 
        20 AS END_DAY_VALUE,
        (CURRENT_DATE - (START_DAY_VALUE + DAYOFWEEK(CURRENT_DATE)::INT)) AS START_DATE,
        (CURRENT_DATE + (END_DAY_VALUE - DAYOFWEEK(CURRENT_DATE)::INT)) AS END_DATE
),

dayCalculations as (
    SELECT
        START_DATE AS WEEK1_START,
        DATEADD(day, 6, START_DATE) AS WEEK1_END,
        DATEADD(day, 7, START_DATE) AS WEEK2_START,
        DATEADD(day, 13, START_DATE) AS WEEK2_END,
        DATEADD(day, 14, START_DATE) AS WEEK3_START,
        DATEADD(day, 20, START_DATE) AS WEEK3_END,
        DATEADD(day, 21, START_DATE) AS WEEK4_START,
        DATEADD(day, 27, START_DATE) AS WEEK4_END
    FROM vars
),

get_history_action_datetime as (
    SELECT 
        id, 
        guid, 
        case_number, 
        datetime as appointment_datetime,
        discipline_code,
        location_code,
        patient_code,
        provider_code,
        status_code,
        is_history_record,
        reschedule_datetime,
        history_action,
        CASE
            WHEN sched.history_action_datetime IS NULL AND sched.is_history_record = false THEN MAX(sched.history_action_datetime) OVER (PARTITION BY sched.guid, sched.patient_code)            
            ELSE sched.history_action_datetime
        END AS history_action_datetime,
        CASE
            WHEN sched.history_action_datetime IS NULL AND sched.is_history_record = false THEN MAX(sched.history_action_datetime::date) OVER (PARTITION BY sched.guid, sched.patient_code) 
            ELSE CAST(sched.history_action_datetime AS DATE)
        END AS action_date
    FROM 
        {{ ref('rtp_ft_appointment') }} sched
),

exclude_data_with_certain_status as (
    SELECT *
    FROM 
        get_history_action_datetime
    WHERE history_action IN ('DELETE', 'RSL DELETE', 'DELETE2', 'RESCHEDULE', 'RSL RESCHEDULE')  
            or history_action is null
),

ranked_records AS (
    SELECT 
        id, 
        history_action_datetime,
        guid, 
        case_number, 
        appointment_datetime,
        discipline_code,
        location_code,
        patient_code,
        provider_code,
        action_date,
        ROW_NUMBER() OVER (
            PARTITION BY guid, case_number, appointment_datetime, discipline_code, location_code, patient_code, DATE_TRUNC('SECOND', history_action_datetime), provider_code
            ORDER BY 
            CASE WHEN is_history_record = FALSE THEN 0 ELSE 1 END,
            history_action_datetime DESC
        ) as row_num
    FROM exclude_data_with_certain_status
),

exclude_duplicates as (
    SELECT 
        id, 
        history_action_datetime, 
        guid, 
        case_number, 
        appointment_datetime,
        discipline_code,
        provider_code,
        location_code,
        patient_code,
        action_date
    FROM ranked_records
    WHERE row_num = 1
),

transform_data as (
    SELECT 
        (SELECT START_DATE FROM vars) AS START_DATE, 
        (SELECT END_DATE FROM vars) AS END_DATE, 
        sched.id, 
        sched.guid as appoint_guid, 
        sched.datetime::date as appointment_date, 
        sched.discipline_code as case_prefix, 
        sched.check_in_datetime as check_in, 
        sched.check_out_datetime as check_out, 
        sched.reschedule_datetime as reschedule_appointment_date, 
        sched.datetime::time as appointment_time,
        sched.datetime as appointment_datetime, 
        sched.type_code as appointment_type, 
        sched.provider_code as provider_code, 
        sched.location_code, 
        loc.name as location_name, 
        loc.city as location_city, 
        loc.state_code as location_state,
        l.territory as location_territory, 
        l.region as location_region, 
        astatus.name as app_status, 
        sched.patient_code, 
        c.guid as case_index,
        c.number as case_number, 
        v.note_type as note_desc, 
        sched.referral_code, 
        sched.is_history_record, 
        sched.history_action,
        ex.history_action_datetime, 
        ex.action_date, 
        DAYOFWEEK(ex.action_date + 1) as action_day, 
        DAYOFWEEK(sched.datetime::date +1) AS dos_day,
        CASE WHEN sched.datetime::date BETWEEN (SELECT WEEK1_START FROM dayCalculations) AND (SELECT WEEK1_END FROM dayCalculations) AND sched.is_history_record = 0 THEN 1 ELSE 0 END AS prev_week_dos,
        CASE WHEN sched.datetime::date BETWEEN (SELECT WEEK2_START FROM dayCalculations) AND (SELECT WEEK2_END FROM dayCalculations) AND (sched.is_history_record = 0) THEN 1 ELSE 0 END cur_week_dos,  
        CASE WHEN sched.datetime::date BETWEEN (SELECT WEEK3_START FROM dayCalculations) AND (SELECT WEEK3_END FROM dayCalculations) AND (sched.is_history_record = 0) THEN 1 ELSE 0 END next_week_dos,
        CASE WHEN sched.datetime::date BETWEEN (SELECT WEEK4_START FROM dayCalculations) AND (SELECT WEEK4_END FROM dayCalculations) AND (sched.is_history_record = 0) THEN 1 ELSE 0 END after_next_week_dos
    FROM     
        {{ ref('rtp_ft_appointment') }} sched
    INNER JOIN {{ ref('rtp_dm_location') }} loc on loc.code = sched.location_code
    INNER JOIN exclude_duplicates ex on ex.id = sched.id and ex.guid = sched.guid
    LEFT JOIN {{ ref('rtp_dm_appointment_type') }} atyp ON atyp.code = sched.type_code
    --LEFT JOIN abaEIList AS abaEI ON abaEI.location_code = sched.location_code
    LEFT JOIN {{ ref('rtp_dm_location_i00255') }} l on l.CODE = sched.location_code
    LEFT JOIN {{ ref('rtp_ft_case') }} c on c.patient_code = sched.patient_code and c.number = sched.case_number
    LEFT JOIN {{ ref('rtp_ft_visit') }} v on v.guid = sched.guid
    LEFT JOIN {{ ref('rtp_dm_appointment_status') }} astatus ON astatus.code = sched.status_code
    WHERE sched.datetime::date BETWEEN START_DATE AND END_DATE 
    AND ex.action_date <= END_DATE  
    AND COALESCE(atyp.limit, '') = ''
    AND l.IS_EARLY_INTERVENTION = false
    AND l.IS_ADVANCED_BEHAVIOR_ANALYSIS = false
    AND sched.patient_code IS NOT NULL
)

-- selected_record AS (
--     SELECT appoint_guid, patient_code, CASE
--     FROM records_with_history_data

-- )

SELECT * FROM transform_data