{{ config(alias='WD_JOB_PROFILE_RESTRICTION_JOB_FAMILY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_restriction_job_family_vw') }}
)

SELECT 
    *
FROM
    stage_data
