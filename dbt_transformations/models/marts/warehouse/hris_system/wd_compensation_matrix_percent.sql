{{ config(alias='WD_COMPENSATION_MATRIX_PERCENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_compensation_matrix_percent_vw') }}
)

SELECT 
    *
FROM
    stage_data
