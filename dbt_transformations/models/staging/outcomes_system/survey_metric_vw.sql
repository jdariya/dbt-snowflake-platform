{{ config(alias='OUTCOMES_SYSTEM_SURVEY_METRIC') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "SURVEYMETRIC")}}
)

SELECT * FROM stage_data