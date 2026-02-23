{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(1)) AS CODE,
    CAST(NAME AS VARCHAR(7)) AS NAME
FROM {{ref('rtp_dm_sex_condensed')}}
WHERE op IN ('i', 'u')