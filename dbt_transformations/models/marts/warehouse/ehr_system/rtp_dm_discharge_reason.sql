{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(100)) AS NAME,
    CAST(CASE_STATUS_CODE AS VARCHAR(15)) AS CASE_STATUS_CODE
FROM {{ref('rtp_dm_discharge_reason_condensed')}}
WHERE op IN ('i', 'u')