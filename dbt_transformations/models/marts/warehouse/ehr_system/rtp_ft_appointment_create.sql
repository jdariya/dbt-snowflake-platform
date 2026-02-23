{{config(materialized='table')}}
SELECT 
    ID,
    CAST(GUID AS VARCHAR(11)) AS GUID,
    CAST(CREATE_DATETIME AS TIMESTAMP) AS CREATE_DATETIME,
    CAST(CREATE_USER_CODE AS VARCHAR(5)) AS CREATE_USER_CODE
FROM {{ref('rtp_ft_appointment_create_condensed')}}
WHERE op IN ('i', 'u')