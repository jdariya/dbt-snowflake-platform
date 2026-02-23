{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(8)) AS CODE,
    CAST(NAME AS VARCHAR(80)) AS NAME,
    CAST(CATEGORY_CODE AS VARCHAR(80)) AS CATEGORY_CODE
FROM {{ref('rtp_dm_diagnosis_condensed')}}
WHERE op IN ('i', 'u')