{{ config(alias='FACT_NOTES_COMMENTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_NOTES_COMMENTS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_NOTES_COMMENTS')}}
    )
)

SELECT * FROM stage_data