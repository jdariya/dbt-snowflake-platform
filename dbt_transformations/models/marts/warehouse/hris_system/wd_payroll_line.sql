{{ config(alias='WD_PAYROLL_LINE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_payroll_line_vw') }}
)

SELECT 
    *
FROM
    stage_data