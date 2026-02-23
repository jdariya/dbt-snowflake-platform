{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(40)) AS NAME
FROM {{ref('rtp_dm_subscriber_relationship_condensed')}}
WHERE op IN ('i', 'u')