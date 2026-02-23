{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    PATIENT_TOKEN
FROM {{ref('rtp_dm_medbridge_patient_condensed')}}
WHERE op IN ('i', 'u')