{{ config(alias='RC_CALL_STANDARD_GREETING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_call_standard_greeting_vw') }}
)

SELECT 
    *
FROM
    stage_data
