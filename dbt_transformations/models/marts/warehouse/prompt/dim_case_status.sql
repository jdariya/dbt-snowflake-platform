{{ config(materialized='table') }}

SELECT
    CASE_STATUS_KEY,
    CASE_STATUS,
    TABLE_RUN_TIMESTAMP,
    CASE_STATUS_KEY AS ID
FROM {{ ref('dim_case_status_condensed') }}
