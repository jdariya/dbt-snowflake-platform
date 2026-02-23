{{ config(alias='WD_PAYROLL_LINE_PAY_COMPONENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PAYROLL_LINE_PAY_COMPONENT')}}
)

SELECT * FROM stage_data