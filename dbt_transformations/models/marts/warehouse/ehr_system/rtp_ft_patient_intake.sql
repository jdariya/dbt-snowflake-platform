{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    PATIENT_CODE,
    CREATE_USER_CODE,
    CREATE_DATETIME,
    COMPLETE_DATETIME,
    MODIFY_DATETIME,
    MODIFY_USER_CODE,
    STATUS_CODE,
    LOCATION_CODE,
    REFERRAL_CODE
FROM {{ref('rtp_ft_patient_intake_condensed')}}
WHERE op IN ('i', 'u')