{{ config(alias='OUTCOMES_SYSTEM_SURVEYP_REDICTION') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "SURVEYPREDICTION")}}
)

SELECT * FROM stage_data