{{ config(alias='RC_COMPANY_BUSINESS_HOUR_RANGE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'COMPANY_BUSINESS_HOUR_RANGE')}}
)

SELECT * FROM stage_data
