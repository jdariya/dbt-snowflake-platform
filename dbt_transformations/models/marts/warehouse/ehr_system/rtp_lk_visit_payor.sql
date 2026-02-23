{{config(materialized='table')}}
SELECT 
    ID,
    VISIT_GUID,
    SECONDARY_INSURANCE_GUID,
    PRIMARY_INSURANCE_GUID
FROM {{ref('rtp_lk_visit_payor_condensed')}}
WHERE op IN ('i', 'u')