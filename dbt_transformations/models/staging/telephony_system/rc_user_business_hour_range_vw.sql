{{ config(alias='RC_USER_BUSINESS_HOUR_RANGE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_BUSINESS_HOUR_RANGE')}}
)

SELECT * FROM stage_data
