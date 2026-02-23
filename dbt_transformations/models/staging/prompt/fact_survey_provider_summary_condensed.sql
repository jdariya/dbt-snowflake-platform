{{ config(alias='FACT_SURVEY_PROVIDER_SUMMARY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_SURVEY_PROVIDER_SUMMARY')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_SURVEY_PROVIDER_SUMMARY')}}
    )
)

SELECT * FROM stage_data
