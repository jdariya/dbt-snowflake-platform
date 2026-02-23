{{ config(alias='GA_LABEL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('ga_label_vw') }}
)

SELECT 
    *
FROM
    stage_data
