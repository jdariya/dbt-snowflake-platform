{{ config(alias='RC_ACCOUNT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_account_vw') }}
)

SELECT 
    *
FROM
    stage_data
