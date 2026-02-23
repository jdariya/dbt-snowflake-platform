{{ config(alias='WD_WORKER_POSITION_COMPENSATION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_compensation_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
