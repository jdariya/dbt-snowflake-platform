{{ config(alias='FACT_PATIENT_CREDITS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_PATIENT_CREDITS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_PATIENT_CREDITS')}}
    )
)

SELECT * FROM stage_data