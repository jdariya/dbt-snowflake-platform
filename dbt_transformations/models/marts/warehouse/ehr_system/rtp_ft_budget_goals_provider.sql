{{config(materialized='table')}}
SELECT 
    ID,
    PROVIDER_CODE,
    DISCIPLINE_CODE,
    DATE,
    VISITS,
    NEW_PATIENTS,
    UNITS,
    RV_UNITS,
    CHARGES,
    PAYMENTS
FROM {{ref('rtp_ft_budget_goals_provider_condensed')}}
WHERE op IN ('i', 'u')