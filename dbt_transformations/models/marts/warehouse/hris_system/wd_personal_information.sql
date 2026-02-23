{{ config(alias='WD_PERSONAL_INFORMATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_personal_information_vw') }}
)

SELECT 
    *
FROM
    stage_data
