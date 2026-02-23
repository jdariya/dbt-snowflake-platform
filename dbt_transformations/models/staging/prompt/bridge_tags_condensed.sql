{{ config(alias='BRIDGE_TAGS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'BRIDGE_TAGS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'BRIDGE_TAGS')}}
    )
)

SELECT * FROM stage_data