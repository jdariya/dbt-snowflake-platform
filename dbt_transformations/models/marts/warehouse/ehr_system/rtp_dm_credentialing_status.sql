{{config(materialized='table')}}
SELECT 
    NAME,
    ID,
    CODE
FROM {{ref('rtp_dm_credentialing_status_condensed')}}
WHERE op IN ('i', 'u')