{{ config(alias='RC_CHAT_MEMBER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CHAT_MEMBER')}}
)

SELECT * FROM stage_data
