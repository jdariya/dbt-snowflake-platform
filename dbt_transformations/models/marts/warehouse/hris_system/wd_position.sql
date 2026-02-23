{{ config(alias='WD_POSITION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_vw') }}
)

SELECT 
    *
FROM
    stage_data
