{{config(materialized='table')}}
SELECT 
    VISIT_TYPE_ID,
    FACILITY_ID,
    VISIT_TYPE_NAME,
    DEFAULT_DURATION,
    VISIT_TYPE_KEY,
    TABLE_RUN_TIMESTAMP,
    VISIT_TYPE_KEY AS ID
FROM {{ ref('dim_visit_type_condensed') }}
