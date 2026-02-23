{{ config(materialized='table') }}

SELECT
    CPT_CODE_ID,
    CPT_CODE,
    CPT_DESCRIPTION,
    CPT_CODE_KEY,
    CPT_CODE_KEY AS ID
FROM {{ ref('dim_cpt_code_details_condensed') }}
