{{config(materialized='table')}}
SELECT 
    ID,
    VISIT_GUID,
    BEST,
    WORST,
    ROW_NUMBER,
    PAIN_LOCATION
FROM {{ref('rtp_ft_visit_pain_rating_condensed')}}
WHERE op IN ('i', 'u')