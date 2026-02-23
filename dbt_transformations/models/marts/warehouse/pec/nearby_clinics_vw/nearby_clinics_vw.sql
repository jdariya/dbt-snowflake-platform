
{{ config(alias='PEC_NEARBY_CLINICS_VW') }}

WITH nearby_clinics_stage_data AS (
    SELECT 
        *
    FROM
        {{ ref('nearby_clinics') }}
)

SELECT * FROM nearby_clinics_stage_data
