{{ config(alias='WD_OVERRIDE_BALANCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_override_balance_vw') }}
)

SELECT 
    *
FROM
    stage_data
