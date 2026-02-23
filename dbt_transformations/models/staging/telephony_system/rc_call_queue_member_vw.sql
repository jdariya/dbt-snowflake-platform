{{ config(alias='RC_CALL_QUEUE_MEMBER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALL_QUEUE_MEMBER')}}
)

SELECT * FROM stage_data
