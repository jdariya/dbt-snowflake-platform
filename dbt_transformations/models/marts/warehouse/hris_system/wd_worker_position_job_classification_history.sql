{{ config(alias='WD_WORKER_POSITION_JOB_CLASSIFICATION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_job_classification_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
