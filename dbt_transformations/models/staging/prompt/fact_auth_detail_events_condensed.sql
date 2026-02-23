{{ config(alias='FACT_AUTH_DETAIL_EVENTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_AUTH_DETAIL_EVENTS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_AUTH_DETAIL_EVENTS')}}
    )
)

SELECT * FROM stage_data