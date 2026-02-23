{{ config(alias='FACT_CODE_UTILIZATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_CODE_UTILIZATION')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_CODE_UTILIZATION')}}
    )
)

SELECT * FROM stage_data