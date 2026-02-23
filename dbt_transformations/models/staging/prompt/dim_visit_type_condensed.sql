{{ config(alias='DIM_VISIT_TYPE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_VISIT_TYPE')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_VISIT_TYPE')}}
    )
)

SELECT * FROM stage_data
