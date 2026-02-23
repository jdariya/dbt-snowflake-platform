{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    PATIENT_CODE,
    CREATE_USER_CODE,
    CREATE_DATETIME,
    DATETIME,
    CASE_NUMBER,
    CODE,
    SUBTYPE_CODE,
    DESCRIPTION,
    MODIFY_DATETIME,
    MODIFY_USER_CODE,
    PROVIDER_CODE,
    LOCATION_CODE,
    RECIPIENT_USER_CODE
FROM {{ref('rtp_ft_document_condensed')}}
WHERE op IN ('i', 'u')