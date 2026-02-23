{{ config(alias='RC_MESSAGE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_message_vw') }}
)

SELECT 
    *
FROM
    stage_data
