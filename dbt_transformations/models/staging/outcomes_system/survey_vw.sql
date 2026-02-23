{{ config(alias='OUTCOMES_SYSTEM_SURVEY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "SURVEY")}}
)

SELECT * FROM stage_data