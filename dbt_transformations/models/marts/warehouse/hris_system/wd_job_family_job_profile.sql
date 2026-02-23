{{ config(alias='WD_JOB_FAMILY_JOB_PROFILE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_family_job_profile_vw') }}
)

SELECT 
    *
FROM
    stage_data
