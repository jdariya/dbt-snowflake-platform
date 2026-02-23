{{ config(alias='WD_POSITION_WORKER_TYPE_RESTRICTION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_worker_type_restriction_vw') }}
)

SELECT 
    *
FROM
    stage_data
