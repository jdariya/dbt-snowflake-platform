{{ config(alias='RC_USER_FEATURE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_FEATURE')}}
)

SELECT * FROM stage_data
