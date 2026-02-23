{{config(materialized='table')}}
SELECT 
    BATCH_ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    ID,
    NAME,
    OP
FROM {{ref('rtp_dm_appointment_type_grouping_condensed')}}
WHERE op IN ('i', 'u')