{{config(materialized='table')}}
SELECT 
    ID,
    ROW_NUMBER,
    GUID,
    TITLE,
    STATUS,
    LIMITATION,
    CMS_SEVERITY_MODIFIER
FROM {{ref('rtp_ft_outcomes_system_score_summaries_condensed')}}
WHERE op IN ('i', 'u')