{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    COMMENT
FROM {{ref('rtp_ft_survey_comment_condensed')}}
WHERE op IN ('i', 'u')