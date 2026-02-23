{{ config(alias='BRIDGE_TASK_FOLLOWERS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'BRIDGE_TASK_FOLLOWERS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'BRIDGE_TASK_FOLLOWERS')}}
    )
)

SELECT * FROM stage_data