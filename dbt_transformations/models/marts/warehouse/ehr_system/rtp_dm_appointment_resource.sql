{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME,
    QUANTITY,
    LOCATION_CODE
FROM {{ref('rtp_dm_appointment_resource_condensed')}}
WHERE op IN ('i', 'u')