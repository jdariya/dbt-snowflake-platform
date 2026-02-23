{{config(materialized='table')}}
SELECT 
    REMARK_CODE,
    TABLE_RUN_TIMESTAMP,
    REMARK_CODE_DESCRIPTION,
    REMARK_CODE_KEY,
    REMARK_CODE_KEY AS ID
FROM {{ ref('dim_remark_codes_condensed') }}