{{ config(alias='DIM_PLACE_OF_SERVICE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_PLACE_OF_SERVICE')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_PLACE_OF_SERVICE')}}
    )
)

SELECT * FROM stage_data