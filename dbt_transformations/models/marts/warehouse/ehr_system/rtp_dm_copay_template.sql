{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_copay_template_condensed')}}
WHERE op IN ('i', 'u')