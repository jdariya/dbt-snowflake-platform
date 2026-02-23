{{ config(alias='RC_EMAIL_NOTIFICATION_SMS_EMAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_email_notification_sms_email_vw') }}
)

SELECT 
    *
FROM
    stage_data
