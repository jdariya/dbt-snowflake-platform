{{ config(alias='WD_ORGANIZATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_vw') }}
)

SELECT 
    *
FROM
    stage_data
