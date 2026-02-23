{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
    TAGS_GROUP_KEY,
    TAG_KEY,
    TAG_KEY AS ID
FROM {{ ref('bridge_tags_condensed') }}