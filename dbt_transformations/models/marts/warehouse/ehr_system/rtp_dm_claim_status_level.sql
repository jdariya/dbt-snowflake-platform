{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(1)) AS CODE,
    CAST(NAME AS VARCHAR(30)) AS NAME
FROM {{ref('rtp_dm_claim_status_level_condensed')}}
WHERE op IN ('i', 'u')