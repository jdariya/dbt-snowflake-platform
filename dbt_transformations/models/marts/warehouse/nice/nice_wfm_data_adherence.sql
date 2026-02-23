{{ config(alias='NICE_WFM_DATA_ADHERENCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_wfm_data_adherence_vw') }}
)

SELECT 
    *
FROM
    stage_data
