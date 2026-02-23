{{ config(alias='WD_JOB_PROFILE_CLASSIFICATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_classification_vw') }}
)

SELECT 
    *
FROM
    stage_data
