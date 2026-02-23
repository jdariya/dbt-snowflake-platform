{{ config(alias='WD_WORKER_POSITION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_vw') }}
)

SELECT 
    *
FROM
    stage_data
