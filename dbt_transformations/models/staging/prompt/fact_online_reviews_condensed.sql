{{ config(alias='FACT_ONLINE_REVIEWS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_ONLINE_REVIEWS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_ONLINE_REVIEWS')}}
    )
)

SELECT * FROM stage_data