{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
	PATIENT_ALERT_TRIGGER_GROUP_KEY,
	"TRIGGER",
    PATIENT_ALERT_TRIGGER_GROUP_KEY AS ID
FROM {{ ref('dim_patient_alert_triggers_group_condensed') }}