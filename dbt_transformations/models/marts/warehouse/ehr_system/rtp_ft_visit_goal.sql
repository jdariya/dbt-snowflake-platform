{{config(materialized='table')}}
SELECT 
    ROW_NUMBER,
    RESULT,
    COMMENT,
    ID,
    GUID,
    GOAL,
    SHORT_LONG,
    TIME_FRAME
FROM {{ref('rtp_ft_visit_goal_condensed')}}
WHERE op IN ('i', 'u')