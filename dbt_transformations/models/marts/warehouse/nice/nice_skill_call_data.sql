{{ config(alias='NICE_SKILL_CALL_DATA') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_skill_call_data_vw') }}
)

SELECT 
    *
FROM
    stage_data
