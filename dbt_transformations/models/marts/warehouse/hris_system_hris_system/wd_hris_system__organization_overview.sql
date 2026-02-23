{{ config(alias='WD_HRIS_SYSTEM__ORGANIZATION_OVERVIEW') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_hris_system__organization_overview_vw') }}
)

SELECT 
    *
FROM
    stage_data
