{{ config(alias='WD_ORGANIZATION_ROLE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_role_vw') }}
)

SELECT 
    *
FROM
    stage_data
