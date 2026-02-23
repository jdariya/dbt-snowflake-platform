{{ config(alias='RC_CALL_STANDARD_GREETING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALL_STANDARD_GREETING')}}
)

SELECT * FROM stage_data
