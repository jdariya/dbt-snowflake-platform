{{ config(alias='NICE_TEAM') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_team_vw') }}
)

SELECT 
    *
FROM
    stage_data
