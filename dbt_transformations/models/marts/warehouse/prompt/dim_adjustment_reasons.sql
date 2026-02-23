{{ config(materialized='table') }}

SELECT
    ADJUSTMENT_REASON_CODE,
    ADJUSTMENT_REASON_CODE_DESCRIPTION,
    ADJUSTMENT_REASON_KEY,
    TABLE_RUN_TIMESTAMP,
    ADJUSTMENT_REASON_KEY AS ID
FROM {{ ref('dim_adjustment_reasons_condensed') }}
