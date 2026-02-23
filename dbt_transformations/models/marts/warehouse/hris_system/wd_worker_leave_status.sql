{{ config(alias='WD_WORKER_LEAVE_STATUS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_leave_status_vw') }}
)

SELECT 
    *
FROM
    stage_data
