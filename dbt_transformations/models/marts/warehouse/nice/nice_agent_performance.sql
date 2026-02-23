{{ config(alias='NICE_AGENT_PERFORMANCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_agent_performance_vw') }}
)

SELECT 
    *
FROM
    stage_data
