{{ config(alias='FACT_CAPACITY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_CAPACITY')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_CAPACITY')}}
    )
)

SELECT * FROM stage_data
