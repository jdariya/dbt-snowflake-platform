
{{ config(alias='PEC_PROVIDERS') }}

WITH provider_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_PROVIDERS")}}
    WHERE
        _fivetran_deleted = FALSE
)

SELECT
    TRIM(CAST(src.title AS VARCHAR(256)), ' \t\n\r') AS CLINIC_NAME,
    TRIM(CAST(src.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE,
    TRIM(CAST(src.provider_name AS VARCHAR(256)), ' \t\n\r') AS PROVIDER_NAME,
    TRIM(CAST(COALESCE(src.phonetic_pronunciation, '') AS VARCHAR(256)), ' \t\n\r') AS PHONETIC_PRONUNCIATION,
    TRIM(CAST(src.ehr_system_provider_id AS VARCHAR(256)), ' \t\n\r') AS EHR_SYSTEM_ID,
    TRIM(CAST(COALESCE(src.degree, '') AS VARCHAR(256)), ' \t\n\r') AS DEGREE,
    TRIM(CAST(src.gender AS VARCHAR(256)), ' \t\n\r') AS GENDER,
    TRIM(CAST(src.languages_spoken AS VARCHAR(256)), ' \t\n\r') AS LANGUAGES_SPOKEN,
    TRIM(CAST(src.direct_access AS VARCHAR(256)), ' \t\n\r') AS DIRECT_ACCESS,
    TRIM(CAST(COALESCE(src.services_specialties, '') AS VARCHAR(256)), ' \t\n\r') AS SERVICES_SPECIALTIES
FROM provider_stage_data src
INNER JOIN {{ ref('clinic_information')}} clinic
    ON src.clinic_cost_code = clinic.cost_code
ORDER BY src.title ASC
