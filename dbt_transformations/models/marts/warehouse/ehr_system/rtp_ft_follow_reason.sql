{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    CODE,
    COMPANY_CODE,
    ROW_NUMBER
FROM {{ref('rtp_ft_follow_reason_condensed')}}
WHERE op IN ('i', 'u')