{{ config(alias='DIM_INSURANCE_DETAIL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_INSURANCE_DETAIL')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_INSURANCE_DETAIL')}}
    )
)

SELECT * FROM stage_data
