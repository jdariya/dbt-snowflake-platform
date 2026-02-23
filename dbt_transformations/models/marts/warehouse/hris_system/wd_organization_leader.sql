{{ config(alias='WD_ORGANIZATION_LEADER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_leader_vw') }}
)

SELECT 
    *
FROM
    stage_data
