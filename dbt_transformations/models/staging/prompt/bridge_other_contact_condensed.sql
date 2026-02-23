{{ config(alias='BRIDGE_OTHER_CONTACT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'BRIDGE_OTHER_CONTACT')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'BRIDGE_OTHER_CONTACT')}}
    )
)

SELECT * FROM stage_data