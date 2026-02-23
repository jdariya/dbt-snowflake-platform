{{ config(alias='PHYSICIAN_GROUPS_OVERVIEW') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('physician_groups_overview_vw') }}
)

SELECT 
    *
FROM
    stage_data
