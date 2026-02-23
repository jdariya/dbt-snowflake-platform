{{config(materialized='table')}}
SELECT 
    CAST(LENGTH AS VARCHAR(5)) AS LENGTH, 
    ID, 
    CAST(CODE AS VARCHAR(5)) AS CODE, 
    CAST(LIMIT AS VARCHAR(40)) AS LIMIT, 
    CAST(IS_NEW_PATIENT AS BOOLEAN) AS IS_NEW_PATIENT, 
    CAST(NAME AS VARCHAR(40)) AS NAME, 
    CAST(COMMENT AS VARCHAR(81)) AS COMMENT
FROM {{ref('rtp_dm_appointment_type_condensed')}}
WHERE op IN ('i', 'u')