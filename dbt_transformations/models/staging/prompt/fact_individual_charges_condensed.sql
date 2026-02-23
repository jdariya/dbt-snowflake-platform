{{ config(alias='FACT_INDIVIDUAL_CHARGES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_INDIVIDUAL_CHARGES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_INDIVIDUAL_CHARGES')}}
    )
)

SELECT * FROM stage_data