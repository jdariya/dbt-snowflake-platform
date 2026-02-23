{{ config(alias='WD_PERSON_DISABILITY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_person_disability_vw') }}
)

SELECT 
    *
FROM
    stage_data
