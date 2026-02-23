{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(2)) AS CODE,
    CAST(NAME AS VARCHAR(200)) AS NAME
FROM {{ref('rtp_dm_place_of_service_condensed')}}
WHERE op IN ('i', 'u')