{{ config(alias='DIM_REMARK_CODES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_REMARK_CODES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_REMARK_CODES')}}
    )
)

SELECT * FROM stage_data