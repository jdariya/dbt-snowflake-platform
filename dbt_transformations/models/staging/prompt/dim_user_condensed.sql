{{ config(alias='DIM_USER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_USER')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_USER')}}
    )
)

SELECT * FROM stage_data
