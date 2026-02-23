{{ config(alias='RC_CHAT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CHAT')}}
)

SELECT * FROM stage_data
