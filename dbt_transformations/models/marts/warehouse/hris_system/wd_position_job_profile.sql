{{ config(alias='WD_POSITION_JOB_PROFILE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_job_profile_vw') }}
)

SELECT 
    *
FROM
    stage_data
