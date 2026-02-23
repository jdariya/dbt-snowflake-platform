{{ config(alias='FACT_DAILY_PLAN_OF_CARE_COMPLIANCE_SNAPSHOT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_DAILY_PLAN_OF_CARE_COMPLIANCE_SNAPSHOT')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_DAILY_PLAN_OF_CARE_COMPLIANCE_SNAPSHOT')}}
    )
)

SELECT * FROM stage_data