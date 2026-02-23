{{ config(alias='WD_WORKER_SECONDARY_TERMINATION_REASON') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_worker_secondary_termination_reason_vw') }}
)

SELECT 
    *
FROM
    stage_data
