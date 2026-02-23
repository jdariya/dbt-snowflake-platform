{{ config(alias='WD_POSITION_ORGANIZATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_position_organization_vw') }}
)

SELECT 
    *
FROM
    stage_data
