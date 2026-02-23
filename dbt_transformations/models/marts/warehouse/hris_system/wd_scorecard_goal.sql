{{ config(alias='WD_SCORECARD_GOAL') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_scorecard_goal_vw') }}
)

SELECT 
    *
FROM
    stage_data
