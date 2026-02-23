{{ config(alias='RC_CALLER_BLOCKING_SETTING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALLER_BLOCKING_SETTING')}}
)

SELECT * FROM stage_data
