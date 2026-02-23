{{ config(alias='RC_MESSAGE_TO') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_message_to_vw') }}
)

SELECT 
    *
FROM
    stage_data
