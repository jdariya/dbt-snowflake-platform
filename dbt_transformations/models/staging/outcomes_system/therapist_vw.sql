{{ config(alias='OUTCOMES_SYSTEM_THERAPIST') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "THERAPIST")}}
)

SELECT * FROM stage_data