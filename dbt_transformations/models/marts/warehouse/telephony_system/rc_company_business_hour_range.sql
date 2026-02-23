{{ config(alias='RC_COMPANY_BUSINESS_HOUR_RANGE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_company_business_hour_range_vw') }}
)

SELECT 
    *
FROM
    stage_data
