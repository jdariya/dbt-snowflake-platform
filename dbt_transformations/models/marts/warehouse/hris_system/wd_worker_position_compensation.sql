{{ config(alias='WD_WORKER_POSITION_COMPENSATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_compensation_vw') }}
)

SELECT 
    *
FROM
    stage_data
