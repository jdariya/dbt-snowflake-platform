{{ config(alias='WD_HRIS_SYSTEM__EMPLOYEE_OVERVIEW') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_hris_system__employee_overview_vw') }}
)

SELECT 
    *
FROM
    stage_data
