{{ config(alias='DC_CPT_CODES') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('dc_cpt_codes_vw') }}
)

SELECT 
    *
FROM
    stage_data