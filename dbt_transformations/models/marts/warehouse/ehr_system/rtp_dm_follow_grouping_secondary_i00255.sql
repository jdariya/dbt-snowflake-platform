{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME
FROM {{ref('rtp_dm_follow_grouping_secondary_i00255_condensed')}}
WHERE op IN ('i', 'u')