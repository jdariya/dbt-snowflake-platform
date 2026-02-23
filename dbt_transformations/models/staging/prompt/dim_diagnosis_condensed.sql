{{ config(alias='DIM_DIAGNOSIS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_DIAGNOSIS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_DIAGNOSIS')}}
    )
)

SELECT * FROM stage_data
