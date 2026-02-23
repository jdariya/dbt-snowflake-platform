{{ config(alias='NICE_SKILL_DISPOSITION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_skill_disposition_vw') }}
)

SELECT 
    *
FROM
    stage_data
