{{ config(alias='WD_HRIS_SYSTEM__JOB_OVERVIEW') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_hris_system__job_overview_vw') }}
)

SELECT 
    *
FROM
    stage_data
