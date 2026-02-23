{{ config(alias='RC_CHAT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_chat_vw') }}
)

SELECT 
    *
FROM
    stage_data
