
{{ config(alias='PEC_SPECIALTIES') }}

WITH specialties_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_SPECIALTIES")}}
    WHERE
        _fivetran_deleted = FALSE
)

SELECT
    REPLACE(REGEXP_REPLACE(TRIM(CAST(UPPER(src.title) AS VARCHAR(256)), ' \t\n\r'), '[\\(\\)]', ''), ' ', '_') AS SPECIALTY_SERVICE,
    TRIM(CAST(src.title AS VARCHAR(256)), ' \t\n\r') AS SPECIALTY_NAME,
    TRIM(CAST(src.workflow_system_display_name AS VARCHAR(256)), ' \t\n\r') AS ZT_DISPLAY_NAME,
    TRIM(CAST(src.specialty_keywords AS VARCHAR(256)), ' \t\n\r') AS KEYWORDS,
    TRIM(CAST(src.peds_specialty AS VARCHAR(10)), ' \t\n\r') AS PEDS_SPECIALTY,
    TRIM(CAST(src.ptproviders AS VARCHAR(10)), ' \t\n\r') AS PT_PROVIDERS,
    TRIM(CAST(src.ortho_specialties AS VARCHAR(10)), ' \t\n\r') AS ORTHO_SPECIALTY
FROM specialties_stage_data src
ORDER BY src.title ASC
