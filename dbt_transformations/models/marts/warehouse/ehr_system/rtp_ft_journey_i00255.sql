{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    REFERRAL_NOTIFICATION_CODE
FROM {{ref('rtp_ft_journey_i00255_condensed')}}
WHERE op IN ('i', 'u')