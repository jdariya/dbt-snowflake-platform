{{ config(alias='WD_JOB_CLASSIFICATION_GROUP') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_classification_group_vw') }}
)

SELECT 
    *
FROM
    stage_data
