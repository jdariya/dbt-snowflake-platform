{{ config(alias='FACT_FLR_SURVEYS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_FLR_SURVEYS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_FLR_SURVEYS')}}
    )
)

SELECT * FROM stage_data