{{config(materialized='table')}}
SELECT 
    AUTHORIZATION_GUID,
    ID,
    CHARGE_GUID
FROM {{ref('rtp_lk_charge_authorization_condensed')}}
WHERE op IN ('i', 'u')