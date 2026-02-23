{{ config(alias='WD_SCORECARD') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_scorecard_vw') }}
)

SELECT 
    *
FROM
    stage_data
