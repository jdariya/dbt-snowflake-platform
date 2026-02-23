{{config(materialized='table')}}
SELECT 
    ID,
    ROW_NUMBER,
    CODE,
    FUNCTION,
    RIGHTS
FROM {{ref('rtp_dm_user_rights_condensed')}}
WHERE op IN ('i', 'u')