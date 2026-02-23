{{ config(alias='WD_ABSENCE_INPUT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_absence_input_vw') }}
)

SELECT 
    *
FROM
    stage_data
