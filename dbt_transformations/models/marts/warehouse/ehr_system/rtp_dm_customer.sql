{{config(materialized='table')}}
SELECT 
    DATABASE_NAME,
    ID,
    CUSTOMER_NAME
FROM {{ref('rtp_dm_customer_condensed')}}
WHERE op IN ('i', 'u')