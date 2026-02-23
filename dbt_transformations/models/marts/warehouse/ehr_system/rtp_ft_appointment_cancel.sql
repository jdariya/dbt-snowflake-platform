{{config(materialized='table')}}
SELECT 
    ID,
    CAST(GUID AS VARCHAR(11)) AS GUID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(COMMENT AS VARCHAR(65535)) AS COMMENT
FROM {{ref('rtp_ft_appointment_cancel_condensed')}}
WHERE op IN ('i', 'u')