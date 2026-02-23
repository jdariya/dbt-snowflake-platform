{{config(materialized='table')}}
SELECT 
    ID,
    CHARGE_CODE,
    ACTIVITY,
    CHARGE_DESCRIPTION,
    MINUTES,
    GUID,
    ROW_NUMBER

FROM {{ref('rtp_ft_timebased_activity_condensed')}}
WHERE op IN ('i', 'u')