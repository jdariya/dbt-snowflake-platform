{{ config(alias='DIM_REFERRING_PROVIDER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_REFERRING_PROVIDER')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_REFERRING_PROVIDER')}}
    )
)

SELECT * FROM stage_data