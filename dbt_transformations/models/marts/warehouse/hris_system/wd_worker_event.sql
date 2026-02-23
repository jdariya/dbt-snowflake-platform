{{ config(alias='WD_WORKER_EVENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_event_vw') }}
)

SELECT 
    *
FROM
    stage_data
