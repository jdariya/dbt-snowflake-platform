{{ config(alias='WD_WORKER_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
