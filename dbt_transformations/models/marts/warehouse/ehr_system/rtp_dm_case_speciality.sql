{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_case_speciality_condensed')}}
WHERE op IN ('i', 'u')