{{ config(alias='WD_WORKER_POSITION_END_EMPLOYMENT_REASON') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_position_end_employment_reason_vw') }}
)

SELECT 
    *
FROM
    stage_data
