
{{ config(alias='PEC_EHR_SYSTEM_INSURANCE_PR_VW') }}

WITH ehr_system_stage_data AS (
    SELECT 
        *
    FROM
        {{ref('ehr_system_insurance_vw')}} 
)

SELECT * FROM ehr_system_stage_data
