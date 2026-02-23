{{ config(alias='NICE_AGENT_PERFORMANCE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "AGENT_PERFORMANCE")}}
)

SELECT * FROM stage_data