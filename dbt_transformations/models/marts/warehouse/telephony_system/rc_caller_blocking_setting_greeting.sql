{{ config(alias='RC_CALLER_BLOCKING_SETTING_GREETING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_caller_blocking_setting_greeting_vw') }}
)

SELECT 
    *
FROM
    stage_data
