

WITH lc AS (
Select
     lc.patient_number
    ,lc.service_date
    ,lc.case_code
    ,lc.location_code
    ,case when lc.case_code_prefix = 'SP' then 'Speech appointments' else 'Non-speech appointments' end as Core_Units_Speech_Filter
    ,sum( case when cpt in ('97113') then lc.charge_units else 0 end) as Aquatic_Therapy_Units
    ,sum( case when cpt in ('97140') then lc.charge_units else 0 end) as Manual_Therapy
    ,sum( case when cpt in ('97530') then lc.charge_units else 0 end) as Therapeutic_Activity_TA_Units
    ,sum( case when cpt in ('97112') then lc.charge_units else 0 end) as Neuro_Muscular_Re_Ed_NM_Units
    ,sum( case when cpt in ('97110') then lc.charge_units else 0 end) as Therapeutic_Exercise_TE_Units
    ,sum( case when cpt in ('97535') then lc.charge_units else 0 end) as Self_Care_Units
    ,sum(case when lc.category_currently = 'CORE' AND cpt not in ('97113', '97140','97530', '97112', '97110', '97535') then charge_units else null end) as Other_Core_Units
    ,sum(case when lc.category_currently = 'CORE' then charge_units else null end) as Core_Units
    ,sum(lc.charge_units) as Units
    --,COUNT(DISTINCT CASE WHEN lc.visit_by_dos_case_doc > 0 THEN lc.orig_ticket_index ELSE NULL END) as Ledger_Visit_Count --we don't have lc.orig_ticket_index
from {{ref('ledger_charge_src') }} lc
--left join {{ref('ledger_charge_src')}} lnew on lnew.patient_code = lc.patient_number and lc.service_date = lnew.service_date and lc.case_code = lnew.case_number and lc.location_code = lnew.location_code 

WHERE lc.service_date >= DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE())) --@StartDate
--AND DATEADD(DAY, 7 - DAYOFWEEK(CURRENT_DATE()) + CASE WHEN DAYOFWEEK(CURRENT_DATE()) < 7 THEN 0 ELSE 7 END, CURRENT_DATE()) --@EndDate
AND lc.case_code_prefix NOT IN ('WO', 'WC', 'WP')
AND lc.CPT NOT Ilike 'X%'
 --and patient_number = '0401673'
    
group by 
     lc.patient_number
    ,lc.service_date
    ,lc.case_code
    ,lc.location_code
    ,lc.case_code_prefix)

,ledger_visit_count as(
    SELECT lc.*,
        MAX(lnew.VISIT) AS Ledger_Visit_Count -- Uncomment if needed
    FROM {{ref('rtp_ft_ledger_new')}} lnew
    LEFT JOIN lc 
        ON lnew.patient_code = lc.patient_number 
        AND lnew.service_date = lc.service_date 
        AND lnew.case_number = lc.case_code 
        AND lnew.location_code = lc.location_code
    GROUP BY 
            lc.patient_number
            ,lc.service_date
            ,lc.case_code
            ,lc.location_code
            ,LC.Core_Units_Speech_Filter
            ,LC.Aquatic_Therapy_Units
            ,LC.Manual_Therapy
            ,LC.Therapeutic_Activity_TA_Units
            ,LC.Neuro_Muscular_Re_Ed_NM_Units
            ,LC.Therapeutic_Exercise_TE_Units
            ,LC.Self_Care_Units
            ,LC.Other_Core_Units
            ,LC.Core_Units
            ,LC.Units
)

-- ,abaEIList AS (
--     SELECT DISTINCT cust.code AS LocationCode
--     FROM {{ref('rtp_dm_custom_table_value') }} AS cust 
--     WHERE cust.custom_table_code = 'GLREG' 
--     AND cust.filter IN ('ABA','EI')
-- )

,had_cte as (
    select
        rsched.guid,
        max(rsched.history_action_datetime) AS History_Action_Datetime --over (partition by rsched.guid order by cast(rsched.guid as varchar(70)) asc) AS History_Action_Datetime
    from {{ref('rtp_ft_appointment') }} rsched
    where rsched.is_history_record = TRUE
    group by
    rsched.guid

)

,ie_lags as (
    select 
        av_ie_lag.Appointment_Date,
        av_ie_lag.Appointment_Time,
        av_ie_lag.Patient_Number,
        av_ie_lag.Appointment_GUID,
        av_ie_lag."IE Lag",
        av_ie_lag."IE Lag < 48hrs Flag",
        av_ie_lag."% IE Lag < 48hrs Denominator"
        from {{ref('appointment_visits_ie_lag') }} av_ie_lag
)
,discharge_date as (
    SELECT
    vis.patient_code, vis.case_number, MAX(vis.service_datetime::date) AS DISCHARGE_DATE 
    FROM {{ref('rtp_ft_visit') }} AS vis 
    WHERE UPPER(vis.note_type) LIKE '%DISCHARGE%' --AND vis.parent_guid IS NULL 
    GROUP BY vis.patient_code, vis.case_number
)

,unique_provider AS (
   SELECT distinct 
        prov.code, 
        prov.name,
        prov.first_name,
        prov.last_name
   FROM 
        {{ ref('rtp_dm_provider') }} prov
)

,dedupe as (
    SELECT
        vis.*,
        av.*,
        ROW_NUMBER() OVER (PARTITION BY av.appointment_guid ORDER BY vis.create_datetime DESC) AS rn
    FROM {{ref('rtp_ft_visit') }} AS vis
    JOIN {{ref('rtp_lk_appointment_visit') }} AS av On av.visit_guid = vis.guid
)

,aptyg AS (
    SELECT 
        rtp_dm_appointment_type.CODE,
        CASE 
            WHEN rtp_dm_appointment_type_grouping.CODE IS NULL THEN 'IN-CLINIC'
            ELSE rtp_dm_appointment_type_grouping.name
        END AS visit_type
    FROM 
        {{ ref('rtp_dm_appointment_type') }}
    LEFT JOIN 
        {{ ref('rtp_dm_appointment_type_grouping') }}
    ON 
        rtp_dm_appointment_type_grouping.CODE = rtp_dm_appointment_type.CODE
),

case_payor AS (
SELECT sched.guid, MAX(NVL(vp.primary_insurance_guid,cpyr.primary_insurance_guid)) AS primary_insurance_guid,
    MAX(CASE 
        WHEN vp.secondary_insurance_guid = cpyr.primary_insurance_guid THEN NULL 
 WHEN vp.secondary_insurance_guid IS NOT NULL AND cpyr.secondary_insurance_guid IS NULL THEN NULL 
        ELSE NVL(vp.secondary_insurance_guid,cpyr.secondary_insurance_guid)
    END) AS secondary_insurance_guid
FROM {{ ref('rtp_ft_appointment')}} AS sched
LEFT JOIN {{ ref('rtp_ft_case')}} AS ftcase ON sched.patient_code = ftcase.patient_code and ftcase.number = sched.case_number
LEFT JOIN {{ ref('rtp_lk_case_payor')}} AS cpyr ON cpyr.case_guid = ftcase.guid
LEFT JOIN {{ ref('rtp_lk_visit_payor')}} AS vp ON vp.visit_guid = sched.guid
LEFT JOIN {{ ref('rtp_dm_appointment_type')}} AS aptyp ON aptyp.code = sched.type_code
WHERE NVL(sched.history_action_datetime,sched.datetime) >= DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE()))
GROUP BY sched.guid 
)

SELECT
      
         TO_DATE(rsched.datetime) AS Appointment_Date -- needs date only
        ,TO_TIME(rsched.datetime) AS Appointment_Time -- needs time only
        ,left(TO_TIME(rsched.datetime),2) AS Appointment_Hour
        ,max(TO_DATE(rsched.datetime)) over (partition by rsched.patient_code, ftcase.guid order by cast(rsched.patient_code as varchar(50)) asc) AS Latest_Appointment_Date -- check this latestappoint.Latest_Appointment_Date
        ,rsched.type_code AS Appointment_Type
        ,atyp.name as Visit_Type_Description
        ,aptyg.visit_type as Visit_Type
        ,rsched.patient_code AS Patient_Number
        ,rsched.provider_code AS Provider_Code
        ,rsched.guid as Appointment_GUID
        ,appointvisit.visit_guid as Ticket_Index
        ,rprov.last_name || ', ' || rprov.first_name || '-' || TO_VARCHAR(rprov.code) AS Provider_Name_and_Code
        ,rsched.location_code AS Location_Code
        ,rcase.location_code AS case_location_code
        ,CASE 
        WHEN (rsched.history_action = 'RESCHEDULE' AND rsched.is_history_record = TRUE) THEN 'Reschedule' 
        WHEN rsched.status_code IS NULL THEN 'Appointment' 
        ELSE apps.name END AS Appointment_Status 
        ,ftcase.guid AS Case_Index --check this, changed from rcase.guid
        ,rsched.case_number AS Case_Code
        ,rsched.discipline_code AS Case_Prefix 
        ,Case When rsched.status_code = 'N' then 1 else 0 end as No_Show -- seeing 0s, investigate if NOSHOW exists
        ,Case When rsched.status_code = 'C' then 1 else 0 end as Cancel  -- seeing 0s, investigate if CANCEL exists
        ,case when ifnull(atyp.limit,'') = 'NV' then 1 else 0 end as Non_Visit
        ,appcancel.code as Cancel_Reason
        ,appcancel.comment as Cancel_Comment

        --Potential CTE Creation
        --,rsched.last_minute_reschedule AS 'Last Minute Reschedule'
        ,CASE WHEN (rsched.flag_code = 'R'
        OR rsched.flag_code IS NULL)
        AND (atyp.limit NOT IN ('NV', 'BLOCK')
        OR atyp.limit IS NULL)
        AND rsched.history_action IN ('RSL RESCHEDULE', 'RESCHEDULE')
        AND DATEDIFF(MINUTE, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) <= 1440 THEN 1
        ELSE 0
        END as Last_Minute_Reschedule
        
        ,visit.sign_datetime as Note_Sign_Date -- can we get this as a datetime stamp rather than a date?
        ,appointcreate.create_user_code as Note_Created_By
        ,visit.note_type as Note_Desc
        
        --Potential CTE Creation
        --,rsched.last_minute_cancel AS 'Last Minute Cancel'
        ,MAX(CASE WHEN rsched.status_code = 'C'
          AND appcancel.code != 'CLERR'
          AND rsched.is_history_record = false
          AND (atyp.limit IS NULL
          OR atyp.limit NOT IN ('NV', 'BLOCK'))
          AND DATEDIFF(MINUTE, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) <= 1440 THEN 1
          WHEN rsched.status_code = 'C'
          AND rsched.history_action IN ('DELETE', 'DELETE2', 'RSL DELETE')
          AND (atyp.limit IS NULL
          OR atyp.limit NOT IN ('NV', 'BLOCK'))
          AND appcancel.code != 'CLERR'
          THEN 1
          ELSE 0
       END) as Last_Minute_Cancel

        ,CASE
            WHEN DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400 
                AND rsched.status_code = 'C'
                AND IFNULL(appcancel.code, '') NOT IN ('ERROR', 'CANER') 
                AND rsched.is_history_record = 0 
            THEN 1
            WHEN rsched.status_code = 'N' AND rsched.is_history_record = 0 
            THEN 1
            WHEN WEEKOFYEAR(rsched.datetime) <> WEEKOFYEAR(rsched.reschedule_datetime) 
                AND DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400 
                AND rsched.reschedule_datetime > TO_DATE(rsched.datetime) -- needs to datetime::date
                AND rsched.history_action = 'RESCHEDULE' 
            THEN 1
            WHEN appcancel.code = 'CANER' AND rsched.is_history_record = 1 
                AND DATEDIFF(SECOND, rsched.datetime, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime)) > -86400 --check this
            THEN 1
            ELSE 0
        END AS Arrival_Rate_Numerator

        ,CASE
            WHEN DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400 
                AND rsched.status_code = 'C' 
                AND IFNULL(appcancel.code, '') NOT IN ('CANER') 
                AND rsched.is_history_record = 0 
            THEN 1
            WHEN rsched.status_code = 'N' AND rsched.is_history_record = 0 
            THEN 1
            WHEN rsched.status_code IN ('I', 'O') AND rsched.is_history_record = FALSE 
            THEN 1
            WHEN WEEKOFYEAR(rsched.datetime) <> WEEKOFYEAR(rsched.reschedule_datetime) 
                AND (DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < '86400') -- check this
                AND rsched.reschedule_datetime > TO_DATE(rsched.datetime) 
                AND rsched.history_action = 'RESCHEDULE' 
            THEN 1
            WHEN appcancel.code = 'CANER' AND rsched.is_history_record = 1 
                AND DATEDIFF(SECOND, rsched.datetime, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime)) > -86400 
            THEN 1
            ELSE 0
        END AS Arrival_Rate_Denominator

        ,atyp.is_new_patient AS New_Patient_Appointment

        ,case 
            when (
                TO_DATE(rsched.datetime) = max(TO_DATE(rsched.datetime)) over (partition by rsched.patient_code, ftcase.guid order by cast(rsched.patient_code as varchar(50)) asc)
                    and max(TO_DATE(rsched.datetime)) over (partition by rsched.patient_code, ftcase.guid order by cast(rsched.patient_code as varchar(50)) asc) > cast(getdate() as date) 
                    and IFNULL(rsched.status_code,'P') = 'P' -- check this
                )
                then 1 
            else 0 
        end AS Future_Schedule_Flag

        --Missing Discharge_Date, needs to come rtp_ft_case_additional_visit
        ,Case 
            When 
                datediff(day,rcase.latest_visit_date,cast(getdate() as date)) < 30
                    AND 
                        ftcase.status_code = 'ACTIV'
                            AND (rcase.care_end_date IS NULL AND dd.discharge_date IS NULL)
                            then 1 
            else 0
        End as Active_Patient_Flag

        ,ftcase.status_code AS Case_Status --changed from rcase.status_code
        ,casestat.name AS Case_Status_Description

        --Missing Discharge_Date, needs to come rtp_ft_case_additional_visit
         ,CASE 
             WHEN rcase.care_end_date IS NOT NULL OR dd.discharge_date IS NOT NULL 
                 THEN 'Closed' 
             ELSE 'Open' 
        END AS Case_Closure_Status

        ,TO_DATE(ftcase.create_datetime) as Case_Create_Date --changed from rcase.create_datetime
        ,rcase.first_evaluation_date as First_Evaluation_Date --changed from rcase.first_evaluation_date
        ,rcase.next_visit_date AS Next_Visit_Date
        ,rcase.latest_visit_date as latest_visit_date
        ,ftcase.type_code AS Case_Type_Code
        ,casetype.name AS Case_Type_Description
        ,primary_ins.name as Primary_Insurance_Plan_Name
        ,primary_ins.state_code as Primary_Insurance_State
        ,primary_ins.financial_class_code as Primary_Insurance_Financial_Class
        ,insurcat.name as Primary_Insurance_Network_Status

        ,prifclass.name as Primary_Financial_Class

        ,secondary_ins.name as Secondary_Insurance_Plan_Name
        ,secondary_ins.state_code as Secondary_Insurance_State
        ,secondary_ins.financial_class_code as Secondary_Insurance_Financial_Class
        ,secinsurcat.name as Secondary_Insurance_Network_Status

        ,secfclass.name as Secondary_Financial_Class
        ,rsched.is_history_record History_Record
        ,IFNULL(rsched.history_action_datetime,had.History_Action_Datetime) as history_action_datetime


    --      , CASE
    --     WHEN TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date) 
    --         AND rsched.status_code IN ('I', 'O') 
    --         AND rsched.is_history_record = 0
    --         AND DATEDIFF(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >= 0
    --     THEN 
    --         (SELECT 
    --             IFNULL(SUM(CASE 
    --             WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
    --             ELSE 0 
    --             END) - 1, 0)
    --         FROM 
    --             {{ref('calendar_dim') }}  cal
    --         WHERE 
    --             cal.DATE_AT BETWEEN TO_DATE(ftcase.create_datetime) AND TO_DATE(rcase.first_evaluation_date)
    --         )
    --     ELSE NULL
    -- END AS "IE Lag"

    --     ,Case 
    --     When 
    --         TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date)
    --             AND rsched.status_code IN ('I', 'O') 
    --                 AND rsched.is_history_record = 0
    --                     AND datediff(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >= 0
    --                         and (SELECT 
    --                         IFNULL(SUM(CASE 
    --                         WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
    --                         ELSE 0 
    --                         END) - 2, 0) <=2
    --                     FROM 
    --                        {{ref('calendar_dim') }}  cal
    --                     WHERE 
    --                         cal.DATE_AT BETWEEN TO_DATE(ftcase.create_datetime) AND TO_DATE(rcase.first_evaluation_date)
    --                     )
    --     then 1 else null
    -- End as "IE Lag < 48hrs Flag"
    
    -- ,Case
    --     When
    --         TO_DATE(rsched.datetime) = TO_DATE(rcase.first_evaluation_date) 
    --             AND rsched.status_code in ('I', 'O')
    --                 AND rsched.is_history_record = 0
    --                     AND datediff(day, TO_DATE(ftcase.create_datetime), TO_DATE(rcase.first_evaluation_date)) >=0
    --                         AND (SELECT 
    --                     IFNULL(SUM(CASE 
    --                     WHEN EXTRACT(DAYOFWEEK FROM cal.DATE_AT) BETWEEN 1 AND 5 THEN 1 
    --                     ELSE 0 
    --                     END) - 1, 0) >=0
    --                 FROM 
    --                     {{ref('calendar_dim') }} cal
    --                 WHERE 
    --                     cal.DATE_AT BETWEEN TO_DATE(ftcase.create_datetime) AND TO_DATE(rcase.first_evaluation_date)
    --                 )
    --     then 1 else null
    -- End as "% IE Lag < 48hrs Denominator"
    ,av_ie_lag."IE Lag"
    ,av_ie_lag."IE Lag < 48hrs Flag"
    ,av_ie_lag."% IE Lag < 48hrs Denominator"

    ,lc.Core_Units
    ,lc.Units
    ,ledger_visit_count.Ledger_Visit_Count
    ,lc.Aquatic_Therapy_Units
    ,lc.Manual_Therapy
    ,lc.Therapeutic_Activity_TA_Units
    ,lc.Neuro_Muscular_Re_Ed_NM_Units
    ,lc.Therapeutic_Exercise_TE_Units
    ,lc.Self_Care_Units
    ,lc.Other_Core_Units
    ,lc.Core_Units_Speech_Filter
    ,CONCAT(TO_DATE(rsched.datetime), rsched.location_code, rsched.provider_code) AS _Key
    ,CONCAT(TO_DATE(rsched.datetime), rsched.location_code) AS _Key2
    ,loc.department_code as Department_Code

    from {{ref('rtp_ft_appointment') }} as rsched
    left join {{ref('rtp_ft_case') }} ftcase on rsched.patient_code = ftcase.patient_code and ftcase.number = rsched.case_number
    left join {{ref('rtp_dm_case_status') }} casestat on casestat.code = ftcase.status_code
    left join {{ref('rtp_dm_case_type') }} casetype on casetype.code = ftcase.type_code and left(ftcase.number, 2) = casetype.discipline_code
    left join {{ref('rtp_dm_appointment_type') }} atyp on atyp.code = rsched.type_code
    left join aptyg on aptyg.code = rsched.type_code
    left join dedupe appointvisit on rsched.guid = appointvisit.appointment_guid and appointvisit.rn = 1
    left join unique_provider rprov on rprov.code = rsched.provider_code
    left join {{ref('rtp_ft_appointment_cancel') }} appcancel on appcancel.guid = rsched.guid
    left join {{ref('rtp_ft_visit') }} visit on visit.guid = appointvisit.visit_guid
    left join {{ref('rtp_ft_appointment_create') }} appointcreate on appointcreate.guid = rsched.guid
    left join {{ref('case_data') }} rcase on rcase.patient_code = rsched.patient_code and rcase.number = rsched.case_number
    left join case_payor payor on rsched.guid = payor.guid
    left join {{ref('rtp_ft_patient_insurance') }} pins ON payor.primary_insurance_guid = pins.guid
    left join {{ref('rtp_dm_insurance') }} primary_ins on primary_ins.code = pins.insurance_code
    left join {{ref('rtp_dm_insurance_category') }} insurcat on insurcat.code = primary_ins.category_code
    left join {{ref('rtp_dm_financial_class') }} prifclass on prifclass.code = primary_ins.financial_class_code
    left join {{ref('rtp_ft_patient_insurance') }} sec_pins ON payor.secondary_insurance_guid = sec_pins.guid
    left join  {{ref('rtp_dm_insurance') }} secondary_ins on secondary_ins.code = sec_pins.insurance_code
    left join {{ref('rtp_dm_insurance_category') }} secinsurcat on secinsurcat.code = secondary_ins.category_code
    left join {{ref('rtp_dm_financial_class') }} secfclass on secfclass.code = secondary_ins.financial_class_code
    left join {{ref('calendar_dim') }} cal on cal.date_at = TO_DATE(rsched.datetime)
   -- left join {{ref('rtp_dm_custom_table_value') }} abaEI ON abaEI.code = rsched.location_code
    inner join {{ref('rtp_dm_location_i00255') }} loc on loc.code = rsched.location_code
    left join {{ref ('rtp_dm_appointment_status') }} apps on apps.code = rsched.status_code
    left join lc on lc.patient_number = rsched.patient_code 
                    and lc.case_code = rsched.case_number
                    and lc.location_code = rsched.location_code
                    and lc.service_date = TO_DATE(rsched.datetime)
                    and rsched.status_code in ('I', 'O')
    left join ledger_visit_count on ledger_visit_count.patient_number = rsched.patient_code 
                    and ledger_visit_count.case_code = rsched.case_number
                    and ledger_visit_count.location_code = rsched.location_code
                    and ledger_visit_count.service_date = TO_DATE(rsched.datetime)
                    and rsched.status_code in ('I', 'O')
    --left join latestappoint on latestappoint.patient_code = rsched.patient_code
    --left join abaEIList abaEI on abaEI.locationCode = rsched.location_code
    left join had_cte had on had.guid = rsched.guid
    left join ie_lags av_ie_lag on av_ie_lag.Appointment_Date = TO_DATE(rsched.datetime) and av_ie_lag.Appointment_Time = TO_TIME(rsched.datetime) and av_ie_lag.Patient_Number = rsched.patient_code and av_ie_lag.Appointment_GUID = rsched.guid
    left join discharge_date dd on dd.patient_code = rsched.patient_code and dd.case_number = rsched.case_number 
    -- inner join dedupe on dedupe.visit_guid = appointvisit.visit_guid and dedupe.appointment_guid = rsched.guid

    
    where TO_DATE(rsched.datetime) >= DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE())) --@StartDate
--AND DATEADD(DAY, 7 - DAYOFWEEK(CURRENT_DATE()) + CASE WHEN DAYOFWEEK(CURRENT_DATE()) < 7 THEN 0 ELSE 7 END, CURRENT_DATE()) --@EndDate
and ((IFNULL(rsched.status_code,' ') IN ('C','I','O','N',' ') AND rsched.is_history_record = FALSE) or (rsched.history_action = 'CANCEL' AND appcancel.code = 'CANER') or (rsched.history_action = 'RESCHEDULE' AND rsched.is_history_record = TRUE)) -- Change the values to the single letter, appointment and reschedule (done) is null (need to figure out how to filter for this)
and (loc.IS_ADVANCED_BEHAVIOR_ANALYSIS = false and loc.IS_EARLY_INTERVENTION = false)
--and rsched.patient_code = '0001194' --and TO_DATE(rsched.datetime) = '2024-05-08'
    GROUP BY
    rsched.datetime,
    RSCHED.HISTORY_ACTION_DATETIME,
    had.History_Action_Datetime,
    RSCHED.RESCHEDULE_DATETIME,
    apps.name,
    TO_DATE(rsched.datetime),
    TO_TIME(rsched.datetime),
    LEFT(rsched.datetime, 2),
    rsched.flag_code,
    atyp.name,
    atyp.limit,
    ftcase.number,
    ftcase.care_end_date,
    rsched.type_code,
    rsched.patient_code,
    rsched.provider_code,
    rsched.guid,
    rcase.guid,
    rprov.last_name || ', ' || rprov.first_name || '-' || TO_VARCHAR(rprov.code),
    appointvisit.visit_guid,
    rsched.location_code,
    rcase.location_code,
    rsched.status_code,
    ftcase.guid,
    rsched.case_number,
    rsched.discipline_code,
    appcancel.code,
    appcancel.comment,
    visit.sign_datetime,
    appointcreate.create_user_code,
    visit.note_type,
    atyp.is_new_patient,
    rcase.status_code,
    ftcase.status_code,
    casestat.name,
    rcase.case_status_description,
    rcase.create_datetime,
    ftcase.create_datetime,
    rcase.first_evaluation_date,
    ftcase.care_start_date,
    rcase.next_visit_date,
    dd.discharge_date,
    rcase.type_code,
    ftcase.type_code,
    rcase.case_type_description,
    casetype.name,
    primary_ins.name,
    primary_ins.state_code,
    primary_ins.financial_class_code,
    insurcat.name,
    prifclass.name,
    secfclass.name,
    secondary_ins.name,
    secondary_ins.state_code,
    secondary_ins.financial_class_code,
    secinsurcat.name,
    rsched.is_history_record,
    RSCHED.HISTORY_ACTION,
    rcase.care_end_date,
    rcase.latest_visit_date,
    av_ie_lag."IE Lag",
    av_ie_lag."IE Lag < 48hrs Flag",
    av_ie_lag."% IE Lag < 48hrs Denominator",
    lc.Core_Units,
    lc.Units,
    ledger_visit_count.Ledger_Visit_Count,
    lc.Aquatic_Therapy_Units,
    lc.Manual_Therapy,
    lc.Therapeutic_Activity_TA_Units,
    lc.Neuro_Muscular_Re_Ed_NM_Units,
    lc.Therapeutic_Exercise_TE_Units,
    lc.Self_Care_Units,
    lc.Other_Core_Units,
    lc.Core_Units_Speech_Filter,
    loc.department_code,
    aptyg.visit_type
