{{ config(alias='DIM_GUARANTORS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_GUARANTORS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_GUARANTORS')}}
    )
)

SELECT * FROM stage_data
