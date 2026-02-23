{{ config(alias='FACT_PATIENT_APPLIED_AMOUNTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_PATIENT_APPLIED_AMOUNTS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_PATIENT_APPLIED_AMOUNTS')}}
    )
)

SELECT * FROM stage_data