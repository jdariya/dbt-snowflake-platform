{{config(materialized='table')}}
SELECT 
    ID,
    CODE,
    REGION,
    AREA,
    TERRITORY,
    ACCOUNTING_CODE,
    ACCOUNTING_NAME,
    DEPARTMENT_CODE,
    IS_ADVANCED_BEHAVIOR_ANALYSIS,
    IS_EARLY_INTERVENTION,
    GOLIVE_DATE,
    OVERRIDE_LOCATION_CODE
FROM {{ref('rtp_dm_location_i00255_condensed')}}
WHERE op IN ('i', 'u')