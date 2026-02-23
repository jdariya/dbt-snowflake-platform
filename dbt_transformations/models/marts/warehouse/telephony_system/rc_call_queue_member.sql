{{ config(alias='RC_CALL_QUEUE_MEMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_call_queue_member_vw') }}
)

SELECT 
    *
FROM
    stage_data
