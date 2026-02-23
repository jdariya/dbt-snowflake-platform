{{config(materialized='table')}}
SELECT 
    ID,
    ADJUSTMENT_CODE,
    NAME
FROM {{ref('rtp_dm_adjustment_bad_debt_grouping_i00255_condensed')}}
WHERE op IN ('i', 'u')