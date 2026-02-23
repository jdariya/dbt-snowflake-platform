{{ config(alias='WD_WORKER_POSITION_ORGANIZATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_organization_vw') }}
)

SELECT 
    *
FROM
    stage_data
