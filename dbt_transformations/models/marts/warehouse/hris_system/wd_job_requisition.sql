{{ config(alias='WD_JOB_REQUISITION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_requisition_vw') }}
)

SELECT 
    *
FROM
    stage_data
