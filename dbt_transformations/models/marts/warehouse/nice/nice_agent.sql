{{ config(alias='NICE_AGENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_agent_vw') }}
)

SELECT 
    *
FROM
    stage_data
