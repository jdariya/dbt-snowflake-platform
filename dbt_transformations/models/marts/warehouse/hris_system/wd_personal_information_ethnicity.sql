{{ config(alias='WD_PERSONAL_INFORMATION_ETHNICITY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_personal_information_ethnicity_vw') }}
)

SELECT 
    *
FROM
    stage_data
