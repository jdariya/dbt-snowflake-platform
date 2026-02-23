{{ config(alias='OUTCOMES_SYSTEM_QUESTION') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "QUESTION")}}
)

SELECT * FROM stage_data