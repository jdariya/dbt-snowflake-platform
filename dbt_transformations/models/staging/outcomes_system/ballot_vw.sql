{{ config(alias='OUTCOMES_SYSTEM_BALLOT') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "BALLOT")}}
)

SELECT * FROM stage_data