{{ config(alias='DIM_RELATED_CAUSE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_RELATED_CAUSE')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_RELATED_CAUSE')}}
    )
)

SELECT * FROM stage_data