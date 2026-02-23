{{ config(alias='WD_ORGANIZATION_ROLE_WORKER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_organization_role_worker_vw') }}
)

SELECT 
    *
FROM
    stage_data
