{{ config(alias='DIM_AUTH_DETAIL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_AUTH_DETAIL')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_AUTH_DETAIL')}}
    )
)

SELECT * FROM stage_data
