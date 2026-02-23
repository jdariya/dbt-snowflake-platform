{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(80)) AS NAME,
    CAST(CATEGORY_CODE AS VARCHAR(5)) AS CATEGORY_CODE,
    CAST(IS_CUSTOM AS BOOLEAN) AS IS_CUSTOM
FROM {{ref('rtp_dm_follow_condensed')}}
WHERE op IN ('i', 'u')