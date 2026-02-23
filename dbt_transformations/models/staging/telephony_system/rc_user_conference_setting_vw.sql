{{ config(alias='RC_USER_CONFERENCE_SETTING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_CONFERENCE_SETTING')}}
)

SELECT * FROM stage_data
