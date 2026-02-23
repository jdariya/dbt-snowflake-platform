{{ config(alias='WD_WORKER_POSITION_JOB_CLASSIFICATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_job_classification_vw') }}
)

SELECT 
    *
FROM
    stage_data
