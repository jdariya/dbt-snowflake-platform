{{ config(alias='PHYSICIAN_GROUPS_PRACTICE_LOCATIONS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('physician_groups_practice_locations_vw') }}
)

SELECT 
    *
FROM
    stage_data