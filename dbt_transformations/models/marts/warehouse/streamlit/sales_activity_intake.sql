{{ config(alias='SALES_ACTIVITY_INTAKE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('sales_activity_intake_vw') }}
)

SELECT 
    *
FROM
    stage_data
