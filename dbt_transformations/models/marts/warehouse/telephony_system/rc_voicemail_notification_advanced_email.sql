{{ config(alias='RC_VOICEMAIL_NOTIFICATION_ADVANCED_EMAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_voicemail_notification_advanced_email_vw') }}
)

SELECT 
    *
FROM
    stage_data
