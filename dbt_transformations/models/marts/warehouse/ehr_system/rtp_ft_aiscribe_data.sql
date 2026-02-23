{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    CREATED_DATETIME,
    VISIT_GUID,
    PATIENT_CODE,
    IS_PROCESSED,
    IS_SUBRECORDS_PROCESSED
FROM {{ref('rtp_ft_aiscribe_data_condensed')}}
WHERE op IN ('i', 'u')