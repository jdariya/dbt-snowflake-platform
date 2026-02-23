{{ config(alias='WD_ADDRESS_SUBREGION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_address_subregion_vw') }}
)

SELECT 
    *
FROM
    stage_data
