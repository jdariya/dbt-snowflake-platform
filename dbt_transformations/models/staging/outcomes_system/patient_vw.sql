{{ config(alias='OUTCOMES_SYSTEM_PATIENT') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "PATIENT")}}
)

SELECT * FROM stage_data