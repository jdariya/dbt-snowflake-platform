{{ config(alias='RC_ACCOUNT_CALL_LOG_LEG') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_account_call_log_leg_vw') }}
)

SELECT 
    *
FROM
    stage_data
