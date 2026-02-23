{{ config(alias='FACT_BLOCKED_CPT_CODE_RULES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_BLOCKED_CPT_CODE_RULES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_BLOCKED_CPT_CODE_RULES')}}
    )
)

SELECT * FROM stage_data
