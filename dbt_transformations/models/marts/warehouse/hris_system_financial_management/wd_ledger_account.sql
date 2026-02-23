{{ config(alias='WD_LEDGER_ACCOUNT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_ledger_account_vw') }}
)

SELECT 
    *
FROM
    stage_data
