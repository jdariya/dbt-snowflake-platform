{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    PATIENT_CODE,
    CASE_NUMBER,
    VISIT_GUID,
    LOCATION_CODE,
    PROVIDER_CODE,
    CREATE_USER_CODE,
    CREATE_DATETIME,
    STATUS,
    REPORTING_CODE,
    TEMPLATE_CODE,
    DATE
FROM {{ref('rtp_ft_mips_condensed')}}
WHERE op IN ('i', 'u')