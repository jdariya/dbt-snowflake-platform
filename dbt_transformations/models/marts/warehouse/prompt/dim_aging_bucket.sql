{{ config(materialized='table') }}

SELECT 
    AGING_BUCKET_KEY,
    RANGE_START,
    RANGE_END,
    DESCRIPTION,
    TABLE_RUN_TIMESTAMP,
    AGING_BUCKET_KEY AS ID
FROM {{ ref('dim_aging_bucket_condensed') }}
