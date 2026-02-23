{{ config(alias='WD_WORKER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_vw') }}
)

SELECT 
    *
FROM
    stage_data
