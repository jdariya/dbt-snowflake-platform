{{config(materialized='table')}}
SELECT 
    FUNCTIONAL_STATUS_CATEGORY,
    PRIOR_PERCENTAGE,
    ID,
    ROW_NUMBER,
    GUID,
    CURRENT_PERCENTAGE,
    PRIOR,
    CURRENT_VALUE
FROM {{ref('rtp_ft_visit_functional_status_condensed')}}
WHERE op IN ('i', 'u')