{{ config(alias='WD_PAYROLL_LINE_RELATED_CALCULATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PAYROLL_LINE_RELATED_CALCULATION')}}
)

SELECT * FROM stage_data