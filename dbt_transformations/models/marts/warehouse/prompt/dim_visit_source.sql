{{config(materialized='table')}}
SELECT 
    VISIT_SOURCE_KEY,
    VISIT_SOURCE_CODE,
    VISIT_SOURCE_DESCRIPTION,
    TABLE_RUN_TIMESTAMP,
    VISIT_SOURCE_KEY AS ID
FROM {{ ref('dim_visit_source_condensed') }}
