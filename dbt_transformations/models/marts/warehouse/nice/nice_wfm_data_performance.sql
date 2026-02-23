{{ config(alias='NICE_WFM_DATA_PERFORMANCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_wfm_data_performance_vw') }}
)

SELECT 
    *
FROM
    stage_data
