{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(TYPE_CODE AS VARCHAR(15)) AS TYPE_CODE,
    CAST(NAME AS VARCHAR(65)) AS NAME
FROM {{ref('rtp_dm_case_reason_condensed')}}
WHERE op IN ('i', 'u')