{{ config(alias='WD_CURRENCY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_FINANCIAL_MANAGEMENT', 'CURRENCY')}}
)

SELECT * FROM stage_data
