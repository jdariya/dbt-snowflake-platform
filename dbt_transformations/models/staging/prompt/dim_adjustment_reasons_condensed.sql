{{ config(alias='DIM_ADJUSTMENT_REASONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_ADJUSTMENT_REASONS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_ADJUSTMENT_REASONS')}}
    )
)

SELECT * FROM stage_data
