{{ config(materialized='table') }}
SELECT
    BODYPART,
    DESCRIPTION,
    DIAGNOSIS_KEY,
    EFFECTIVE_DATE,
    EXPIRATION_DATE,
    ICD_CODE,
    ICD_CODE_PRODUCT_ID,
    SIDE_OF_BODY,
    _FILE,
    TABLE_RUN_TIMESTAMP,
    _FIVETRAN_SYNCED
    _MODIFIED,
    ICD_CODE_PRODUCT_ID AS ID
FROM {{ ref('dim_diagnosis_condensed') }}
