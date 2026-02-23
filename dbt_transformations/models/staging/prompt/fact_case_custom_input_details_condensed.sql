{{ config(alias='FACT_CASE_CUSTOM_INPUT_DETAILS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_CASE_CUSTOM_INPUT_DETAILS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_CASE_CUSTOM_INPUT_DETAILS')}}
    )
)

SELECT * FROM stage_data