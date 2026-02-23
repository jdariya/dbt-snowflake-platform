{{ config(materialized='table') }}

SELECT
    BODYPART,
    BODYPART_KEY,
    TABLE_RUN_TIMESTAMP,
    BODYPART_KEY AS ID
FROM {{ ref('dim_bodypart_condensed') }}
