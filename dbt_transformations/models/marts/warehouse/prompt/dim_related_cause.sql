{{config(materialized='table')}}
SELECT
    TABLE_RUN_TIMESTAMP,
    RELATED_CAUSE_KEY,
    RELATED_CAUSE,
    RELATED_CAUSE_CODE,
    RELATED_CAUSE_KEY AS ID
FROM {{ ref('dim_related_cause_condensed') }}