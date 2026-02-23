{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    PATIENT_CODE,
    CREATE_USER_CODE,
    CREATE_DATETIME,
    PENDING_DATE,
    DECLINE_DATE,
    START_DATE,
    END_DATE,
    CASE_NUMBER,
    ENROLLMENT_STATUS,
    VENDOR,
    VENDOR_ACCOUNT_STATUS,
    DECLINE_REASON_CODE,
    PROVIDER_CODE,
    LOCATION_CODE
FROM {{ref('rtp_ft_remote_therapeutic_monitoring_enrollment_condensed')}}
WHERE op IN ('i', 'u')