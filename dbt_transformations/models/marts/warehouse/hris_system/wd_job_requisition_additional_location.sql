{{ config(alias='WD_JOB_REQUISITION_ADDITIONAL_LOCATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_requisition_additional_location_vw') }}
)

SELECT 
    *
FROM
    stage_data
