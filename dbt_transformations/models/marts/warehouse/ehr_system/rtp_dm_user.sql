{{config(materialized='table')}}
SELECT 
    ID,
    CAST(CODE AS VARCHAR(5)) AS CODE,
    CAST(NAME AS VARCHAR(45)) AS NAME,
    CAST(EMAIL AS VARCHAR(60)) AS EMAIL,
    CAST(IS_DISABLED AS BOOLEAN) AS IS_DISABLED,
    LAST_NAME,
    FIRST_NAME,
    LOGIN,
    IS_SYSTEM_ACCOUNT,
    DESCRIPTION

FROM {{ref('rtp_dm_user_condensed')}}
WHERE op IN ('i', 'u')