{{ config(alias='WD_ADDRESS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_address_vw') }}
)

SELECT 
    *
FROM
    stage_data
