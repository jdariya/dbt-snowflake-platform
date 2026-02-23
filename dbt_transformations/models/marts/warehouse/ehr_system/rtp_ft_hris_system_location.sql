{{config(materialized='table')}}
SELECT 
    ID,
    LOCATION_CODE,
    DATE,
    VALUE
FROM {{ref('rtp_ft_hris_system_location_condensed')}}
WHERE op IN ('i', 'u')