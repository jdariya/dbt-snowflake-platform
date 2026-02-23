{{ config(alias='WD_POSITION_LOCATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_location_vw') }}
)

SELECT 
    *
FROM
    stage_data
