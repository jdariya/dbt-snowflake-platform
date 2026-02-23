
{{ config(alias='PEC_SUMMARY_REPORT') }}

WITH clinic_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_CLINIC_INFORMATION_SUMMARY")}}
    WHERE
       clinic_cost_code IS NOT NULL AND
       clinic_name IS NOT NULL AND
       _fivetran_deleted = FALSE AND
       LOWER(clinic_type) = 'prod'
),

nearby_clinics_data AS (
    SELECT
        clinic_cost_code,
        LISTAGG(nearby_clinic_clinic_cost_code, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS nearby_clinic_cost_code,
        LISTAGG(nearby_clinic_name, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS nearby_clinic_name,
        LISTAGG(peds_clinic, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS peds_clinic
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_NEARBY_CLINICS_SUMMARY")}}
    WHERE
        _fivetran_deleted = FALSE
    GROUP BY
        clinic_cost_code
),

provider_data AS (
    SELECT
        clinic_cost_code,
        LISTAGG(provider_name, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS provider_name,
        LISTAGG(provider_npi_number, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS provider_npi_number,
        LISTAGG(services_specialties, '\n') WITHIN GROUP (ORDER BY clinic_cost_code) AS services_specialties,
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_PROVIDERS_SUMMARY")}}
    WHERE
        _fivetran_deleted = FALSE
    GROUP BY
        clinic_cost_code
)

SELECT
    TRIM(CAST(clinic.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE,
    TRIM(CAST(clinic.clinic_name AS VARCHAR(256)), ' \t\n\r') AS CLINIC_NAME,
    TRIM(CAST(clinic.clinic_ehr_system_code AS VARCHAR(256)), ' \t\n\r') AS CLINIC_EHR_SYSTEM_CODE,
    TRIM(CAST(clinic.open_days_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_DAYS_OF_OPERATION,
    TRIM(CAST(clinic.open_hours_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_HOURS_OF_OPERATION,
    TRIM(CAST(COALESCE(providers.provider_name, 'None') AS VARCHAR(20000)), ' \t\n\r') AS PROVIDER_NAME,
    TRIM(CAST(COALESCE(providers.provider_npi_number, 'None') AS VARCHAR(200)), ' \t\n\r') AS PROVIDER_NPI_NUMBER,
    TRIM(CAST(COALESCE(providers.services_specialties, 'None') AS VARCHAR(20000)), ' \t\n\r') AS PROVIDER_SERVICES_SPECIALTIES,
    TRIM(CAST(COALESCE(nearby_clinics.nearby_clinic_name, 'None') AS VARCHAR(20000)), ' \t\n\r') AS NEARBY_CLINIC_NAME,
    TRIM(CAST(COALESCE(nearby_clinics.nearby_clinic_cost_code, 'N/A') AS VARCHAR(20000)), ' \t\n\r') AS NEARBY_CLINIC_COST_CODE,
    TRIM(CAST(clinic.pricing_promotions_only_private_ AS FLOAT), ' \t\n\r') AS IE_PRICING,
    TRIM(CAST(clinic.pricing_promotions_only_private_0 AS FLOAT), ' \t\n\r') AS DV_PRICING,
    REPLACE(TRIM(CAST(clinic.not_accepted_insurance AS VARCHAR(20000)), ' \t\n\r'), '\n\n', '\n') AS NOT_ACCEPTED_INSURANCE,
FROM clinic_data clinic
LEFT JOIN provider_data providers
    ON clinic.clinic_cost_code = providers.clinic_cost_code
LEFT JOIN nearby_clinics_data nearby_clinics
    ON clinic.clinic_cost_code = nearby_clinics.clinic_cost_code
ORDER BY clinic.clinic_name ASC
