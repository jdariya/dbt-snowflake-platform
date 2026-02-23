{{config(materialized='table')}}
SELECT 
    ID,
    PROVIDER_CODE,
    DATE,
    VALUE
FROM {{ref('rtp_ft_hris_system_provider_condensed')}}
WHERE op IN ('i', 'u')