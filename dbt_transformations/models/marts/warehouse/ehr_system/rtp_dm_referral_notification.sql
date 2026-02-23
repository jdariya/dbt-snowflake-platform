{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_referral_notification_condensed')}}
WHERE op IN ('i', 'u')