
{{ config(alias='PEC_EHR_SYSTEM_INSURANCE') }}

WITH ehr_system_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_EHR_SYSTEM_INSURANCE")}}
    WHERE
        _fivetran_deleted = FALSE
)

SELECT
    TRIM(CAST(src.rt_insurance_name AS VARCHAR(256)), ' \t\n\r') AS RT_INSURANCE_NAME,
    TRIM(CAST(src.rt_code AS VARCHAR(256)), ' \t\n\r') AS RT_CODE,
    TRIM(CAST(src.title AS VARCHAR(256)), ' \t\n\r') AS TERRITORY,
    TRIM(CAST(src.region AS VARCHAR(256)), ' \t\n\r') AS REGION,
    TRIM(CAST(src.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE
FROM ehr_system_stage_data src
INNER JOIN {{ ref('clinic_information')}} clinic
    ON src.clinic_cost_code = clinic.cost_code
ORDER BY src.rt_insurance_name ASC
