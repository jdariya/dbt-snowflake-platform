{{ config(alias='WD_PAYROLL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PAYROLL')}}
)

SELECT * FROM stage_data