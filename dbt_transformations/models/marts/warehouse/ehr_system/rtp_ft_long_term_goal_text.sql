{{config(materialized='table')}}
SELECT 
    TEXT,
    ID,
    GUID
FROM {{ref('rtp_ft_long_term_goal_text_condensed')}}
WHERE op IN ('i', 'u')