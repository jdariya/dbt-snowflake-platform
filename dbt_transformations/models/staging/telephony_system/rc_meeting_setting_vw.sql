{{ config(alias='RC_MEETING_SETTING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'MEETING_SETTING')}}
)

SELECT * FROM stage_data
