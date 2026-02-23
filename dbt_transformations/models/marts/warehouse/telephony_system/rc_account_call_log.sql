{{ config(alias='RC_ACCOUNT_CALL_LOG') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_account_call_log_vw') }}
)

SELECT 
    *
FROM
    stage_data
