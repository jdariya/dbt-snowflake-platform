{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(65)) AS NAME
FROM {{ref('rtp_dm_appointment_cancel_condensed')}}
WHERE op IN ('i', 'u')