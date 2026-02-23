{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME,
    SHORT_NAME
FROM {{ref('rtp_dm_remote_therapeutic_monitoring_enrollment_decline_reason_condensed')}}
WHERE op IN ('i', 'u')