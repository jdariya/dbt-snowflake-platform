{{ config(alias='BRIDGE_TASK_ASSIGNEES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'BRIDGE_TASK_ASSIGNEES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'BRIDGE_TASK_ASSIGNEES')}}
    )
)

SELECT * FROM stage_data