{{ config(alias='PHYSICIANS_OVERVIEW') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('physicians_overview_vw') }}
)

SELECT 
    *
FROM
    stage_data