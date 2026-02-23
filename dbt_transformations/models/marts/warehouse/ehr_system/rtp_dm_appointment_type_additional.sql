{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(IS_TIME_PRODUCTIVE AS BOOLEAN) AS IS_TIME_PRODUCTIVE
FROM {{ref('rtp_dm_appointment_type_additional_condensed')}}
WHERE op IN ('i', 'u')