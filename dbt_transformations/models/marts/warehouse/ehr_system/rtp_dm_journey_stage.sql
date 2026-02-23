{{config(materialized='table')}}
SELECT 
    ID,
    CAST(TYPE_CODE AS VARCHAR(5)) AS TYPE_CODE,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(65)) AS NAME
FROM {{ref('rtp_dm_journey_stage_condensed')}}
WHERE op IN ('i', 'u')