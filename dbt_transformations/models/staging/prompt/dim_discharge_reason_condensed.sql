{{ config(alias='DIM_DISCHARGE_REASON') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_DISCHARGE_REASON')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_DISCHARGE_REASON')}}
    )
)

SELECT * FROM stage_data
