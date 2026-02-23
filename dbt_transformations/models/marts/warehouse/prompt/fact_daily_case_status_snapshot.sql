{{ config(materialized='table') }}

SELECT 
    ID,
    CASE_ID,
    PROVIDER_KEY,
    FACILITY_KEY,
    SNAPSHOT_DATE,
    IS_ACTIVE_INDICATOR,
    IS_ENGAGED_INDICATOR,
    IS_LOST_INDICATOR,
    IS_SNOOZED_INDICATOR,
    TABLE_RUN_TIMESTAMP
FROM {{ ref('fact_daily_case_status_snapshot_condensed') }}
