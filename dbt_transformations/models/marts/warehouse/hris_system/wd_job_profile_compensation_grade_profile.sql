{{ config(alias='WD_JOB_PROFILE_COMPENSATION_GRADE_PROFILE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_compensation_grade_profile_vw') }}
)

SELECT 
    *
FROM
    stage_data
