
{{ config(alias='PEC_NEARBY_PEDS_CLINICS') }}

WITH nearby_clinics_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_NEARBY_CLINICS")}}
    WHERE
        peds_clinic = 'Yes' AND
        _fivetran_deleted = FALSE
)

SELECT
    TRIM(CAST(src.title AS VARCHAR(256)), ' \t\n\r') AS CLINIC_NAME,
    TRIM(CAST(src.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE,
    TRIM(CAST(original_clinic.CLINIC_EHR_SYSTEM_CODE AS VARCHAR(256) ), ' \t\n\r') AS CLINIC_EHR_SYSTEM_CODE,
    TRIM(CAST(src.nearby_clinic_name AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_NAME,
    TRIM(CAST(src.nearby_clinic_ehr_system_code AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_EHR_SYSTEM_CODE,
    TRIM(CAST(src.nearby_clinic_clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_COST_CODE,
    TRIM(CAST(src.main_number AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_PHONE_NUMBER,
    TRIM(CAST(src.address AS VARCHAR(256)), ' \t\n\r') AS ADDRESS,
    TRIM(CAST(src.distance_in_miles AS VARCHAR(256)), ' \t\n\r') AS DISTANCE_MILES,
    TRIM(CAST(src.distance_by_time AS VARCHAR(256)), ' \t\n\r') AS DISTANCE_TIME,
    CAST(CASE WHEN src.nearby_clinic_name LIKE '%(ABA)%' OR TRIM(src.brand, ' \t\n\r') = 'Org ABA' THEN TRUE ELSE FALSE END AS BOOLEAN) IS_ABA
FROM nearby_clinics_stage_data src
INNER JOIN {{ ref('clinic_information')}} original_clinic
    ON src.clinic_cost_code = original_clinic.cost_code
ORDER BY src.title ASC, TRY_TO_DOUBLE(REPLACE(REPLACE(src.distance_by_time, ' min', ''), 's', '')) ASC
