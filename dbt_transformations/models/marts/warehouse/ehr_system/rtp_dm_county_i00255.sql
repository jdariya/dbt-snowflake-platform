{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME,
    INSURANCE_CODE
FROM {{ref('rtp_dm_county_i00255_condensed')}}
WHERE op IN ('i', 'u')