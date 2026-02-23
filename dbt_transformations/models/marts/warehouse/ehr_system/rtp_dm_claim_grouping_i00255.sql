{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    NAME,
    GROUPING,
    IS_CLEAN
FROM {{ref('rtp_dm_claim_grouping_i00255_condensed')}}
WHERE op IN ('i', 'u')