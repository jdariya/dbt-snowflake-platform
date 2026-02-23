{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_intake_status_condensed')}}
WHERE op IN ('i', 'u')