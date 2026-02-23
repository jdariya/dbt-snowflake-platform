{{ config(alias='WD_WORKER_POSITION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
