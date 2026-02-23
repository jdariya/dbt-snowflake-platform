{{ config(alias='DIM_TAG_GROUP') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_TAG_GROUP')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_TAG_GROUP')}}
    )
)

SELECT * FROM stage_data