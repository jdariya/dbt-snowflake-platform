{{config(materialized='table')}}
SELECT 
    ID,
    CAST(APPOINTMENT_GUID AS VARCHAR(11)) AS APPOINTMENT_GUID,
    CAST(VISIT_GUID AS VARCHAR(11)) AS VISIT_GUID
FROM {{ref('rtp_lk_appointment_visit_condensed')}}
WHERE op IN ('i', 'u')