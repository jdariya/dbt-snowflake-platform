{{ config(alias='RC_CALL_QUEUE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALL_QUEUE')}}
)

SELECT * FROM stage_data
