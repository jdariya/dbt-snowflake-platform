{{ config(alias='FACT_PATIENT_ALERTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_PATIENT_ALERTS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_PATIENT_ALERTS')}}
    )
)

SELECT * FROM stage_data