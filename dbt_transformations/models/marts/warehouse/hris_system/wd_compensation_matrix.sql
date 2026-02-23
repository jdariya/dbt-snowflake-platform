{{ config(alias='WD_COMPENSATION_MATRIX') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_compensation_matrix_vw') }}
)

SELECT 
    *
FROM
    stage_data
