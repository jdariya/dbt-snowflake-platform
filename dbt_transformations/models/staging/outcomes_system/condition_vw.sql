{{ config(alias='OUTCOMES_SYSTEM_CONDITION') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "CONDITION")}}
)

SELECT * FROM stage_data