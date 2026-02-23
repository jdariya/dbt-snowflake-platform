
{{ config(
    alias='PEC_CLINIC_COMPLETE_SERVICES_VW')
}}

WITH clinic_complete_services_stage_data AS (
    SELECT 
        *
    FROM
        {{ ref('clinic_complete_services') }} 
)

SELECT * FROM clinic_complete_services_stage_data
