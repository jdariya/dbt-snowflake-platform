{{ config(alias='FACT_SURVEY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_SURVEY')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_SURVEY')}}
    )
)

SELECT * FROM stage_data