{{ config(alias='RC_ACCOUNT_CALL_LOG_LEG') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'ACCOUNT_CALL_LOG_LEG')}}
)

SELECT * FROM stage_data
