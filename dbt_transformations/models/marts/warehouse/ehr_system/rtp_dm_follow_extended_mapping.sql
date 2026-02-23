{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_follow_extended_mapping_condensed')}}
WHERE op IN ('i', 'u')