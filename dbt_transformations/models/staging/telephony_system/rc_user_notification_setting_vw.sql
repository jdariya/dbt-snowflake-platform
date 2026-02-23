{{ config(alias='RC_USER_NOTIFICATION_SETTING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_NOTIFICATION_SETTING')}}
)

SELECT * FROM stage_data
