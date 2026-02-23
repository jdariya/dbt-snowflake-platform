{{ config(alias='OUTCOMES_SYSTEM_SITE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "SITE")}}
)

SELECT * FROM stage_data