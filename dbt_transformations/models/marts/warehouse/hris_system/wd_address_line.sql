{{ config(alias='WD_ADDRESS_LINE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_address_line_vw') }}
)

SELECT 
    *
FROM
    stage_data
