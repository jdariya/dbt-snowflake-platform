{{ config(alias='RC_EMAIL_NOTIFICATION_SMS_EMAIL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EMAIL_NOTIFICATION_SMS_EMAIL')}}
)

SELECT * FROM stage_data
