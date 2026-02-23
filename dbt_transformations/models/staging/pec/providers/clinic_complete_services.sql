
{{ config(alias='PEC_CLINIC_COMPLETE_SERVICES') }}

WITH clinic_complete_services_stage_data AS (
    SELECT
        TRIM(title, ' \t\n\r') AS clinic_name,
        TRIM(clinic_cost_code , ' \t\n\r') AS clinic_cost_code,
        TRIM(provider_name, ' \t\n\r') AS provider_name,
        TRIM(ehr_system_provider_id, ' \t\n\r') AS ehr_system_provider_id,
        CONCAT(
            IFF(provider_name IS NULL, '', TRIM(provider_name, ' \t\n\r')),
            ' (',
            IFF(ehr_system_provider_id IS NULL, '', TRIM(ehr_system_provider_id, ' \t\n\r')),
            ')'
        ) AS provider_name_rt_code,
        SPLIT(REPLACE(TRIM(services_specialties, ' \t\n\r'), ', ',','), ',') AS services
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_PROVIDERS")}}
    WHERE
        _fivetran_deleted = FALSE
),

clinic_info_cost_codes AS (
    SELECT
        TRIM(clinic_cost_code, ' \t\n\r') as clinic_cost_code
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_CLINIC_INFORMATION")}}
    WHERE
       clinic_cost_code IS NOT NULL AND
       clinic_name IS NOT NULL AND
       _fivetran_deleted = FALSE
)

SELECT
    CAST(src.clinic_name AS VARCHAR(256)) AS clinic_name,
    CAST(src.clinic_cost_code AS VARCHAR(256)) AS cost_code,
    IFF(SUM(IFF(ARRAY_CONTAINS('PT'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS pt,
    IFF(SUM(IFF(ARRAY_CONTAINS('OT'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS ot,
    IFF(SUM(IFF(ARRAY_CONTAINS('Aquatic Therapy'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS aquatic_therapy,
    IFF(SUM(IFF(ARRAY_CONTAINS('Bells Palsy'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS bells_palsy,
    IFF(SUM(IFF(ARRAY_CONTAINS('Blood Flow Restriction'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS blood_flow_restriction,
    IFF(SUM(IFF(ARRAY_CONTAINS('Concussion'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS concussion,
    IFF(SUM(IFF(ARRAY_CONTAINS('Dry Needling'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS dry_needling,
    IFF(SUM(IFF(ARRAY_CONTAINS('Functional Capacity Evaluation'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS functional_capacity_evaluation,
    IFF(SUM(IFF(ARRAY_CONTAINS('LSVT BIG'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS lsvt_big,
    IFF(SUM(IFF(ARRAY_CONTAINS('Lymphedema PT'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS lymphedema_pt,
    IFF(SUM(IFF(ARRAY_CONTAINS('Lymphedema OT'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS lymphedema_ot,
    IFF(SUM(IFF(ARRAY_CONTAINS('Mckenzie Method'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS mckenzie_method,
    IFF(SUM(IFF(ARRAY_CONTAINS('Pelvic Floor (Female)'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS pelvic_floor_female,
    IFF(SUM(IFF(ARRAY_CONTAINS('Pelvic Floor (Male)'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS pelvic_floor_male,
    IFF(SUM(IFF(ARRAY_CONTAINS('Schroth Method'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS schroth_method,
    IFF(SUM(IFF(ARRAY_CONTAINS('Telehealth'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS telehealth,
    IFF(SUM(IFF(ARRAY_CONTAINS('Toe Walking'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS toe_walking,
    IFF(SUM(IFF(ARRAY_CONTAINS('Torticollis'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS torticollis,
    IFF(SUM(IFF(ARRAY_CONTAINS('Vertigo'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS vertigo,
    IFF(SUM(IFF(ARRAY_CONTAINS('Vestibular'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS vestibular,
    IFF(SUM(IFF(ARRAY_CONTAINS('Work Comp'::VARIANT, src.services), 1, 0)) > 0, 'Yes', 'No') AS work_comp,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('PT'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS pt_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('OT'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS ot_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Aquatic Therapy'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS aquatic_therapy_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Bells Palsy'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS bells_palsy_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Blood Flow Restriction'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS blood_flow_restriction_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Concussion'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS concussion_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Dry Needling'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS dry_needling_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Functional Capacity Evaluation'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS functional_capacity_evaluation_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('LSVT BIG'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS lsvt_big_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Lymphedema PT'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS lymphedema_pt_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Lymphedema OT'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS lymphedema_ot_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Mckenzie Method'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS mckenzie_method_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Pelvic Floor (Female)'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS pelvic_floor_female_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Pelvic Floor (Male)'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS pelvic_floor_male_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Schroth Method'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS schroth_method_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Telehealth'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS telehealth_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Toe Walking'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS toe_walking_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Torticollis'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS torticollis_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Vertigo'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS vertigo_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Vestibular'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS vestibular_providers,
    COALESCE(NULLIF(TRIM(LISTAGG(IFF(ARRAY_CONTAINS('Work Comp'::VARIANT, src.services), src.provider_name_rt_code, NULL), ', ') WITHIN GROUP (ORDER BY src.provider_name)),''), 'None') AS work_comp_providers
FROM
    clinic_complete_services_stage_data src
INNER JOIN clinic_info_cost_codes clinic
    ON src.clinic_cost_code = clinic.clinic_cost_code
GROUP BY
    src.clinic_name, src.clinic_cost_code
ORDER BY src.clinic_name ASC
