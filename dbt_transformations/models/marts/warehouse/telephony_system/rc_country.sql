{{ config(alias='RC_COUNTRY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_country_vw') }}
)

SELECT 
    *
FROM
    stage_data
