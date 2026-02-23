{{ config(alias='WD_PERSONAL_INFORMATION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_personal_information_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
