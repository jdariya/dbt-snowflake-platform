
{{ config(
    alias='PEC_CLINIC_INFORMATION_PR_VW'
)}}

WITH PEC_CLINIC_INFORMATION_PR_VW AS (
    SELECT 
        *
    FROM
        {{ref('clinic_information_vw')}} 
)

SELECT * FROM PEC_CLINIC_INFORMATION_PR_VW
