{{ config(alias='WD_PAYROLL_LINE_RELATED_CALCULATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_payroll_line_related_calculation_vw') }}
)

SELECT 
    *
FROM
    stage_data