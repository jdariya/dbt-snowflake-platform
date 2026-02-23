{{config(materialized='table')}}
SELECT 
    ID,
    ROW_NUMBER,
    CASE_GUID,
    INTAKE_GUID
FROM {{ref('rtp_lk_case_intake_condensed')}}
WHERE op IN ('i', 'u')