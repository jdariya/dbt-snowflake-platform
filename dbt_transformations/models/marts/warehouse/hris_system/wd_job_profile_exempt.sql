{{ config(alias='WD_JOB_PROFILE_EXEMPT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_exempt_vw') }}
)

SELECT 
    *
FROM
    stage_data
