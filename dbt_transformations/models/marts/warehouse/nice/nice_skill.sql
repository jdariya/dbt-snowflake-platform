{{ config(alias='NICE_SKILL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_skill_vw') }}
)

SELECT 
    *
FROM
    stage_data
