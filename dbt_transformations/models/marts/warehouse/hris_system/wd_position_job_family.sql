{{ config(alias='WD_POSITION_JOB_FAMILY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_job_family_vw') }}
)

SELECT 
    *
FROM
    stage_data
