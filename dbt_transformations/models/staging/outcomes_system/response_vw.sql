{{ config(alias='OUTCOMES_SYSTEM_RESPONSE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "RESPONSE")}}
)

SELECT * FROM stage_data