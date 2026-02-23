{{ config(alias='RC_CALLER_BLOCKING_SETTING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_caller_blocking_setting_vw') }}
)

SELECT 
    *
FROM
    stage_data
