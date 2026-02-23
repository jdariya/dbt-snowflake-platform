{{ config(alias='DIM_BODYPART') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_BODYPART')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_BODYPART')}}
    )
)

SELECT * FROM stage_data
