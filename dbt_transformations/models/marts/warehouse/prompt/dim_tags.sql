{{ config(materialized='table') }}

SELECT 
    TAG,
    TAG_KEY,
    TABLE_RUN_TIMESTAMP,
    TAG_KEY AS ID
FROM {{ ref('dim_tags_condensed') }}
