{{config(materialized='table')}}
SELECT 
    PATIENT_ALERT_TRIGGER_KEY,
    TABLE_RUN_TIMESTAMP,
    PATIENT_ALERT_TRIGGER_GROUP_KEY,
    PATIENT_ALERT_TRIGGER_KEY AS ID
FROM {{ ref('bridge_patient_alert_triggers_condensed') }}