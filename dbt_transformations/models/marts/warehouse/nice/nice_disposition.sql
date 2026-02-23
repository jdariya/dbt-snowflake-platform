{{ config(alias='NICE_DISPOSITION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_disposition_vw') }}
)

SELECT 
    *
FROM
    stage_data
