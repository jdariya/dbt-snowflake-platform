{{config(materialized='table')}}
SELECT 
    ID,
    TEMPLATE_CODE,
    CODE,
    NAME
FROM {{ref('rtp_dm_mips_reporting_condensed')}}
WHERE op IN ('i', 'u')