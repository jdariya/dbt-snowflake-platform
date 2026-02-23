{{config(materialized='table')}}
SELECT 
    AUTH_DETAIL_KEY,
    IS_AUTH_CREATED,
    TABLE_RUN_TIMESTAMP,
    AUTH_EVENT_TIMESTAMP,
    IS_AUTH_UPDATED,
    USER_KEY,
    EVENT_KEY,
    EVENT_KEY AS ID
FROM {{ ref('fact_auth_detail_events_condensed') }}
