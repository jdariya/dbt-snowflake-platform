{{config(materialized='table')}}
SELECT 
    TABLE_RUN_TIMESTAMP,
	TAGS_GROUP_KEY,
	TAGS,
    TAGS_GROUP_KEY AS ID
FROM {{ ref('dim_tag_group_condensed') }}