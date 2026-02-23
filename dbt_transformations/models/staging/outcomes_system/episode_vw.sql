{{ config(alias='OUTCOMES_SYSTEM_EPISODE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "EPISODE")}}
)

SELECT * FROM stage_data