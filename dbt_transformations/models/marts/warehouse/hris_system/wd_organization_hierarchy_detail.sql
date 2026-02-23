{{ config(alias='WD_ORGANIZATION_HIERARCHY_DETAIL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_hierarchy_detail_vw') }}
)

SELECT 
    *
FROM
    stage_data
