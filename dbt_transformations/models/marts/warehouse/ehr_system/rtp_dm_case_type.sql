{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(65)) AS NAME,
    CAST(DISCIPLINE_CODE AS VARCHAR(15)) AS DISCIPLINE_CODE
FROM {{ref('rtp_dm_case_type_condensed')}}
WHERE op IN ('i', 'u')