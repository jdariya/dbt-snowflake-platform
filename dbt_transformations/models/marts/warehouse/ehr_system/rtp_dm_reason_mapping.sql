{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(40)) AS NAME,
    CAST(GROUPING AS VARCHAR(40)) AS GROUPING, 
    CAST(RESPONSIBILITY AS VARCHAR(40)) AS RESPONSIBILITY
FROM {{ref('rtp_dm_reason_mapping_condensed')}}
WHERE op IN ('i', 'u')