
{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    COMPANY_CODE,
    CLOSE_DATETIME
    
FROM {{ref('rtp_ft_billbar_close_condensed')}}
WHERE op IN ('i', 'u')