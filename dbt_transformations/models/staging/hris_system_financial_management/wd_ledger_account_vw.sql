{{ config(alias='WD_LEDGER_ACCOUNT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_FINANCIAL_MANAGEMENT', 'LEDGER_ACCOUNT')}}
)

SELECT * FROM stage_data
