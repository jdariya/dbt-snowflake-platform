{{ config(alias='WD_PAYROLL_LINE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PAYROLL_LINE')}}
)

SELECT * FROM stage_data