{{ config(alias='FACT_REVENUE_BY_CPT_CODES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_REVENUE_BY_CPT_CODES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_REVENUE_BY_CPT_CODES')}}
    )
)

SELECT * FROM stage_data
