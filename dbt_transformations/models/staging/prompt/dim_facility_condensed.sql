{{ config(alias='DIM_FACILITY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_FACILITY')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_FACILITY')}}
    )
)

SELECT * FROM stage_data
