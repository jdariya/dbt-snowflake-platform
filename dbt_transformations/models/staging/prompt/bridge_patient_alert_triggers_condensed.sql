{{ config(alias='BRIDGE_PATIENT_ALERT_TRIGGERS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'BRIDGE_PATIENT_ALERT_TRIGGERS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'BRIDGE_PATIENT_ALERT_TRIGGERS')}}
    )
)

SELECT * FROM stage_data