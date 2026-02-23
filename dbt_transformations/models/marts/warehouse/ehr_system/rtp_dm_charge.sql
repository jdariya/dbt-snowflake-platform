{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(30)) AS NAME,
    CAST(CATEGORY_CODE AS VARCHAR(5)) AS CATEGORY_CODE
FROM {{ref('rtp_dm_charge_condensed')}}
WHERE op IN ('i', 'u')