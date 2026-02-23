{{config(materialized='table')}}
SELECT
    PATIENT_ALERT_TRIGGER_KEY,
    TABLE_RUN_TIMESTAMP,
    "TRIGGER",
    PATIENT_ALERT_TRIGGER_KEY AS ID
FROM {{ ref('dim_patient_alert_triggers_condensed') }}