{{config(materialized='table')}}
SELECT 
    ID,
    NAME,
    START_DATE,
    DESCRIPTION,
    VALUE,
    CODE
FROM {{ref('rtp_dm_escalation_target_i00255_condensed')}}
WHERE op IN ('i', 'u')