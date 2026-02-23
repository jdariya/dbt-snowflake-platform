{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_contact_condensed')}}
WHERE op IN ('i', 'u')