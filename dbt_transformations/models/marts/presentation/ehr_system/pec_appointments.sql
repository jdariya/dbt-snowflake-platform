WITH pecStuff AS (
    SELECT 
        PECApptHist.guid, 
        MAX(PECApptHist.EarliestPECInvolvement) AS EarliestPECInvolvement, 
        MAX(PECApptHist.PECSchedAction) AS PECSchedAction, 
        MAX(PECApptHist.PECSchedActionUser) AS PECSchedActionUser,
        MAX(PECApptHist.PECActionApptType) AS PECEarlyActionApptType, 
        MAX(PECApptHist.LatestPECInvolvement) AS LastModifyPEC,
        MAX(PECApptHist.LatestPECSchedAction) AS LastModifyPECSchedAction, 
        MAX(PECApptHist.LatestPECSchedActionUser) AS LastModifyPECSchedActionUser,
        MAX(PECApptHist.LatestPECActionApptType) AS LastModifyPECEarlyActionApptType
    FROM (
            SELECT 
                sched.guid, 
                FIRST_VALUE(sched.history_action_datetime) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS EarliestPECInvolvement,
                FIRST_VALUE(sched.history_action) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS PECSchedAction, 
                FIRST_VALUE(sched.history_action_user_code) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS PECSchedActionUser,
                FIRST_VALUE(sched.type_code) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS PECActionApptType,
                LAST_VALUE(sched.history_action_datetime) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS LatestPECInvolvement,
                LAST_VALUE(sched.history_action) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS LatestPECSchedAction, 
                LAST_VALUE(sched.history_action_user_code) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS LatestPECSchedActionUser,
                LAST_VALUE(sched.type_code) IGNORE NULLS OVER (PARTITION BY sched.guid ORDER BY sched.id ASC) AS LatestPECActionApptType
            FROM {{ ref('rtp_ft_appointment') }} AS sched
            WHERE sched.history_action_user_code LIKE 'PEC%'
            ORDER BY sched.guid, sched.id
         ) AS PECApptHist
    GROUP BY PECApptHist.guid
    ),

appt_stage_history AS (
    SELECT sched.*, p.* exclude(guid)
    FROM {{ ref('rtp_ft_appointment') }} AS sched
    JOIN {{ ref('rtp_dm_appointment_type') }} AS aptyp ON aptyp.code = sched.type_code
    JOIN pecStuff AS p ON p.guid = sched.guid
    )

    SELECT
        appt.guid AS appointment_guid,
        appt_create.CREATE_USER_CODE AS CREATED_BY,
        appt.HISTORY_ACTION_DATETIME AS LAST_MODIFIED_DATE,
        appt_create.CREATE_DATETIME AS CREATED_DATE,
        appt_create.CREATE_DATETIME AS APPOINTMENT_DATE,
        appt.LOCATION_CODE AS RT_LOC,
        loc.TERRITORY AS TERRITORY,
        loc.REGION AS REGION,
        pec.GO_LIVE_DATE AS CLINIC_GO_LIVE_DATE,
        his.IS_HISTORY_RECORD AS IS_HISTORY_RECORD,
        t.IS_NEW_PATIENT AS NEW_PATIENT_APPOINTMENT_FLAG,
        t.code AS APPOINTMENT_TYPE_CODE,
        appt.STATUS_CODE AS APPOINTMENT_STATUS,
        appt_cancel.CODE AS CANCEL_CODE,
        appt_cancel.COMMENT AS CANCEL_COMMENT,
        CASE 
            WHEN his.guid IS NOT NULL THEN TRUE
            ELSE FALSE
        END AS CLINIC_FOLLOW_UP,
        appt.CHECK_IN_DATETIME,
        appt.CHECK_OUT_DATETIME,
        his.LastModifyPECSchedActionUser AS LAST_MODIFIED_BY 
    FROM {{ ref('rtp_ft_appointment') }} appt
    LEFT JOIN {{ ref('rtp_ft_appointment_create') }} appt_create ON appt.guid = appt_create.guid 
    LEFT JOIN {{ ref('rtp_dm_appointment_type') }} t ON appt.type_code = t.code
    LEFT JOIN {{ ref('rtp_ft_appointment_cancel') }} appt_cancel ON appt.guid = appt_cancel.guid
    LEFT JOIN {{ ref('rtp_dm_location_i00255') }} loc ON appt.location_code = loc.code
    JOIN appt_stage_history his ON appt.guid = his.guid and appt.id = his.id
    LEFT JOIN (SELECT DISTINCT CLINIC_EHR_SYSTEM_CODE, TERRITORY, REGION, GO_LIVE_DATE
    FROM  {{ ref('clinic_information') }}) pec on appt.location_code = pec.clinic_ehr_system_code
