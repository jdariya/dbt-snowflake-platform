{{ config(alias='WD_PAYROLL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_payroll_vw') }}
)

SELECT 
    *
FROM
    stage_data