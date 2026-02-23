{{ config(alias='WD_JOB_PROFILE_WORKER_COMPENSATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_worker_compensation_vw') }}
)

SELECT 
    *
FROM
    stage_data
