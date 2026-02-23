{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(40)) AS NAME
FROM {{ref('rtp_dm_patient_status_condensed')}}
WHERE op IN ('i', 'u')