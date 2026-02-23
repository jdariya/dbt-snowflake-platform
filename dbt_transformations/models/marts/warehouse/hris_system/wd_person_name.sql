{{ config(alias='WD_PERSON_NAME') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_person_name_vw') }}
)

SELECT 
    *
FROM
    stage_data
