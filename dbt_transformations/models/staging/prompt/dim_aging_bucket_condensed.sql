{{ config(alias='DIM_AGING_BUCKET') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_AGING_BUCKET')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_AGING_BUCKET')}}
    )
)

SELECT * FROM stage_data
