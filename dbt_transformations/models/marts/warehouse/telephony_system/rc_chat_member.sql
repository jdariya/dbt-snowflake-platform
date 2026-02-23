{{ config(alias='RC_CHAT_MEMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_chat_member_vw') }}
)

SELECT 
    *
FROM
    stage_data
