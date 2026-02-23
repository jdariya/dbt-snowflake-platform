{{config(materialized='table')}}
SELECT 
    ACTION_DATETIME,
    AFTER_END_DATE,
    GUID,
    ID,
    BEFORE_END_DATE,
    ROW_NUMBER
FROM {{ref('rtp_ft_authorization_history_condensed')}}
WHERE op IN ('i', 'u')