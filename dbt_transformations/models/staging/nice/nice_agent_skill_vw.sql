{{ config(alias='NICE_AGENT_SKILL') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "AGENT_SKILL")}}
)

SELECT * FROM stage_data