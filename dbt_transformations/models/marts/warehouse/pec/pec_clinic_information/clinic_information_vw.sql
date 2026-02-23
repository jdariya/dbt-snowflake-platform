
{{ config(
    alias='PEC_CLINIC_INFORMATION_VW'
)}}

WITH PEC_CLINIC_INFORMATION_VW AS (
    SELECT 
        *
    FROM        
        {{ ref('clinic_information') }}
)

SELECT * FROM PEC_CLINIC_INFORMATION_VW