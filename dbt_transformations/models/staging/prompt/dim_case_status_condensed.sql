{{ config(alias='DIM_CASE_STATUS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_CASE_STATUS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_CASE_STATUS')}}
    )
)

SELECT * FROM stage_data
