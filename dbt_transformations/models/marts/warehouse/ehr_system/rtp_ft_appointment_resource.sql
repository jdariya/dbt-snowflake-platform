{{config(materialized='table')}}
SELECT 
    ID,
    APPOINTMENT_GUID,
    CODE
FROM {{ref('rtp_ft_appointment_resource_condensed')}}
WHERE op IN ('i', 'u')