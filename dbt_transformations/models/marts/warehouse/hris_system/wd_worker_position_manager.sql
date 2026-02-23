{{ config(alias='WD_WORKER_POSITION_MANAGER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_manager_vw') }}
)

SELECT 
    *
FROM
    stage_data
