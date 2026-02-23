{{ config(alias='WD_ORGANIZATION_ASSIGNMENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_assignment_vw') }}
)

SELECT 
    *
FROM
    stage_data
