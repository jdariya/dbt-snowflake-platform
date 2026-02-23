{{ config(alias='WD_PAYROLL_LINE_PAY_COMPONENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_payroll_line_pay_component_vw') }}
)

SELECT 
    *
FROM
    stage_data