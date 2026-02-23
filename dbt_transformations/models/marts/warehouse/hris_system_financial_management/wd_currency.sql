{{ config(alias='WD_CURRENCY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_currency_vw') }}
)

SELECT 
    *
FROM
    stage_data
