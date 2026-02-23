{{ config(materialized='table') }}

SELECT
    DISCHARGE_REASON,
    DISCHARGE_REASON_KEY,
    TABLE_RUN_TIMESTAMP,
    DISCHARGE_REASON_KEY AS ID
FROM {{ ref('dim_discharge_reason_condensed') }}
