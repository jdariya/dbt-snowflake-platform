{{ config(alias='WD_WORKER_POSITION_ORGANIZATION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_organization_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
