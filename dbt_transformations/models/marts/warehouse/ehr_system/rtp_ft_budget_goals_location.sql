{{config(materialized='table')}}
SELECT 
    ID,
    LOCATION_CODE,
    DISCIPLINE_CODE,
    DATE,
    VISITS,
    NEW_PATIENTS,
    UNITS,
    RV_UNITS,
    CHARGES,
    PAYMENTS
FROM {{ref('rtp_ft_budget_goals_location_condensed')}}
WHERE op IN ('i', 'u')