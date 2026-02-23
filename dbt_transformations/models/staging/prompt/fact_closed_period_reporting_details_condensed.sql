{{ config(alias='FACT_CLOSED_PERIOD_REPORTING_DETAILS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_CLOSED_PERIOD_REPORTING_DETAILS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_CLOSED_PERIOD_REPORTING_DETAILS')}}
    )
)

SELECT * FROM stage_data