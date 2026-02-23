{{ config(alias='NICE_AGENT_SKILL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_agent_skill_vw') }}
)

SELECT 
    *
FROM
    stage_data
