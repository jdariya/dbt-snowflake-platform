{{ config(alias='WD_JOB_FAMILY_JOB_FAMILY_GROUP') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_family_job_family_group_vw') }}
)

SELECT 
    *
FROM
    stage_data
