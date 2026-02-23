{{ config(alias='DIM_PATIENT_INSURANCE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_PATIENT_INSURANCE')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_PATIENT_INSURANCE')}}
    )
)

SELECT * FROM stage_data