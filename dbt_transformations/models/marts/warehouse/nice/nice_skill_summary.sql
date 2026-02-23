{{ config(alias='NICE_SKILL_SUMMARY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_skill_summary_vw') }}
)

SELECT 
    *
FROM
    stage_data
