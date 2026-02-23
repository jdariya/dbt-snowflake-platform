{{ config(alias='WD_JOB_PROFILE_RESTRICT_TO_COUNTRY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_restrict_to_country_vw') }}
)

SELECT 
    *
FROM
    stage_data
