{{ config(alias='RC_CALLER_BLOCKING_SETTING_GREETING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALLER_BLOCKING_SETTING_GREETING')}}
)

SELECT * FROM stage_data
