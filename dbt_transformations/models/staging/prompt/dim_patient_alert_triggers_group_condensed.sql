{{ config(alias='DIM_PATIENT_ALERT_TRIGGERS_GROUP') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_PATIENT_ALERT_TRIGGERS_GROUP')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_PATIENT_ALERT_TRIGGERS_GROUP')}}
    )
)

SELECT * FROM stage_data