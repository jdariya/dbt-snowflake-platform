{{ config(alias='RC_MISSED_CALL_NOTIFICATION_ADVANCED_EMAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_missed_call_notification_advanced_email_vw') }}
)

SELECT 
    *
FROM
    stage_data
