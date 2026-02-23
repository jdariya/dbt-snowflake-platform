{{ config(alias='RC_ACCOUNT_CALL_LOG') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'ACCOUNT_CALL_LOG')}}
)

SELECT * FROM stage_data
