{{ config(alias='RC_USER_BUSINESS_HOUR_RANGE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_business_hour_range_vw') }}
)

SELECT 
    *
FROM
    stage_data
