{{ config(alias='WD_MILITARY_SERVICE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_military_service_vw') }}
)

SELECT 
    *
FROM
    stage_data
