{{ config(alias='NICE_SLA_SUMMARY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_sla_summary_vw') }}
)

SELECT 
    *
FROM
    stage_data
