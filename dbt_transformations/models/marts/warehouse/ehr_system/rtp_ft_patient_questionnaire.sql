{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    PATIENT_CODE,
    CASE_NUMBER,
    CREATE_DATETIME,
    TEMPLATE_CODE,
    SCORE,
    LOCATION_CODE,
    PROVIDER_CODE,
    VISIT_GUID
FROM {{ref('rtp_ft_patient_questionnaire_condensed')}}
WHERE op IN ('i', 'u')