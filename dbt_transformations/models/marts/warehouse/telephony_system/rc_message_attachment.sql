{{ config(alias='RC_MESSAGE_ATTACHMENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_message_attachment_vw') }}
)

SELECT 
    *
FROM
    stage_data
