{{ config(alias='DC_ICD_10_CODES') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('dc_icd_10_codes_vw') }}
)

SELECT 
    *
FROM
    stage_data