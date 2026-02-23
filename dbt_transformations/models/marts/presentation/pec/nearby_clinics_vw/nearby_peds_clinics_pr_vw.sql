
{{ config(alias='PEC_NEARBY_PEDS_CLINICS_PR_VW') }}

WITH nearby_clinics_stage_data AS (
    SELECT 
        *
    FROM
        {{ref('nearby_peds_clinics_vw')}}  
)

SELECT * FROM nearby_clinics_stage_data