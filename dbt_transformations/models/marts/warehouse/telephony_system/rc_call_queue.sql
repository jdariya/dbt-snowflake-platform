{{ config(alias='RC_CALL_QUEUE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_call_queue_vw') }}
)

SELECT 
    *
FROM
    stage_data
