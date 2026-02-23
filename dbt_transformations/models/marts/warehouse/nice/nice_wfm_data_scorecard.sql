{{ config(alias='NICE_WFM_DATA_SCORECARD') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_wfm_data_scorecard_vw') }}
)

SELECT 
    *
FROM
    stage_data
