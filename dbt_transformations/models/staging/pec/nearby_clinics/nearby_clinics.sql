
{{ config(alias='PEC_NEARBY_CLINICS') }}

WITH nearby_clinics_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_NEARBY_CLINICS")}}
    WHERE
        peds_clinic = 'No' AND
        _fivetran_deleted = FALSE
)

SELECT
    TRIM(CAST(src.title AS VARCHAR(256)), ' \t\n\r') AS CLINIC_NAME,
    TRIM(CAST(src.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE,
    TRIM(CAST(src.nearby_clinic_name AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_NAME,
    TRIM(CAST(src.nearby_clinic_ehr_system_code AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_EHR_SYSTEM_CODE,
    TRIM(CAST(src.nearby_clinic_clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS NEARBY_CLINIC_COST_CODE,
    TRIM(CAST(nearby_clinic.phonetic_pronunciation AS VARCHAR(256)), ' \t\n\r') AS PHONETIC_PRONUNCIATION,
    TRIM(CAST(src.distance_in_miles AS VARCHAR(256)), ' \t\n\r') AS DISTANCE_MILES,
    TRIM(CAST(src.distance_by_time AS VARCHAR(256)), ' \t\n\r') AS DISTANCE_TIME,
    TRIM(CAST(nearby_clinic.current_brand AS VARCHAR(256)), ' \t\n\r') AS CURRENT_BRAND,
    TRIM(CAST(nearby_clinic.address AS VARCHAR(256)), ' \t\n\r') AS ADDRESS,
    TRIM(CAST(nearby_clinic.landmarks AS VARCHAR(256)), ' \t\n\r') AS LANDMARKS,
    TRIM(CAST(nearby_clinic.region AS VARCHAR(256)), ' \t\n\r') AS REGION,
    TRIM(CAST(nearby_clinic.territory AS VARCHAR(256)), ' \t\n\r') AS TERRITORY,
    TRIM(CAST(nearby_clinic.open_days_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_DAYS_OF_OPERATION,
    TRIM(CAST(nearby_clinic.open_hours_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_HOURS_OF_OPERATION,
    TRIM(CAST(nearby_clinic.patient_parking AS VARCHAR(256)), ' \t\n\r') AS PATIENT_PARKING,
    TRIM(CAST(nearby_clinic.wheelchair_access AS VARCHAR(256)), ' \t\n\r') AS WHEELCHAIR_ACCESS,
    TRIM(CAST(nearby_clinic.pool_on_site AS VARCHAR(256)), ' \t\n\r') AS POOL_ON_SITE,
    TRIM(CAST(nearby_clinic.allows_walk_ins AS VARCHAR(256)), ' \t\n\r') AS ALLOWS_WALK_INS,
    TRIM(CAST(nearby_clinic.transportation_provided AS VARCHAR(256)), ' \t\n\r') AS TRANSPORTATION_PROVIDED,
    TRIM(CAST(nearby_clinic.main_number AS VARCHAR(256)), ' \t\n\r') AS MAIN_NUMBER,
    TRIM(CAST(nearby_clinic.fax_number AS VARCHAR(256)), ' \t\n\r') AS FAX_NUMBER,
    TRIM(CAST(nearby_clinic.website AS VARCHAR(256)), ' \t\n\r') AS WEBSITE,
    TRIM(CAST(nearby_clinic.internal_group_email_address AS VARCHAR(256)), ' \t\n\r') AS INTERNAL_GROUP_EMAIL_ADDRESS,
    TRIM(CAST(nearby_clinic.ie_pricing AS FLOAT), ' \t\n\r') AS IE_PRICING,
    TRIM(CAST(nearby_clinic.dv_pricing AS FLOAT), ' \t\n\r') AS DV_PRICING,
    REPLACE(TRIM(CAST(nearby_clinic.not_accepted_insurance AS VARCHAR(20000)), ' \t\n\r'), '\n\n', '\n') AS NOT_ACCEPTED_INSURANCE,
    TRIM(CAST(nearby_clinic.ie_blocks AS VARCHAR(10)), ' \t\n\r') AS IE_BLOCKS,
    TRIM(CAST(nearby_clinic.ie_duration AS VARCHAR(50)), ' \t\n\r') AS IE_DURATION,
    TRIM(CAST(nearby_clinic.ie_schedule_time_white_space AS VARCHAR(100)), ' \t\n\r') AS IE_SCHEDULE_TIME_WHITE_SPACE,
    TRIM(CAST(nearby_clinic.pt AS VARCHAR(10)), ' \t\n\r') AS PT,
    TRIM(CAST(nearby_clinic.ot AS VARCHAR(10)), ' \t\n\r') AS OT,
    TRIM(CAST(nearby_clinic.aquatic_therapy AS VARCHAR(10)), ' \t\n\r') AS AQUATIC_THERAPY,
    TRIM(CAST(nearby_clinic.bells_palsy AS VARCHAR(10)), ' \t\n\r') AS BELLS_PALSY,
    TRIM(CAST(nearby_clinic.blood_flow_restriction AS VARCHAR(10)), ' \t\n\r') AS BLOOD_FLOW_RESTRICTION,
    TRIM(CAST(nearby_clinic.concussion AS VARCHAR(10)), ' \t\n\r') AS CONCUSSION,
    TRIM(CAST(nearby_clinic.dry_needling AS VARCHAR(10)), ' \t\n\r') AS DRY_NEEDLING,
    TRIM(CAST(nearby_clinic.functional_capacity_evaluation AS VARCHAR(10)), ' \t\n\r') AS FUNCTIONAL_CAPACITY_EVALUATION,
    TRIM(CAST(nearby_clinic.lsvt_big AS VARCHAR(10)), ' \t\n\r') AS LSVT_BIG,
    TRIM(CAST(nearby_clinic.lymphedema_pt AS VARCHAR(10)), ' \t\n\r') AS LYMPHEDEMA_PT,
    TRIM(CAST(nearby_clinic.lymphedema_ot AS VARCHAR(10)), ' \t\n\r') AS LYMPHEDEMA_OT,
    TRIM(CAST(nearby_clinic.mckenzie_method AS VARCHAR(10)), ' \t\n\r') AS MCKENZIE_METHOD,
    TRIM(CAST(nearby_clinic.pelvic_floor_female AS VARCHAR(10)), ' \t\n\r') AS PELVIC_FLOOR_FEMALE,
    TRIM(CAST(nearby_clinic.pelvic_floor_male AS VARCHAR(10)), ' \t\n\r') AS PELVIC_FLOOR_MALE,
    TRIM(CAST(nearby_clinic.schroth_method AS VARCHAR(10)), ' \t\n\r') AS SCHROTH_METHOD,
    TRIM(CAST(nearby_clinic.telehealth AS VARCHAR(10)), ' \t\n\r') AS TELEHEALTH,
    TRIM(CAST(nearby_clinic.toe_walking AS VARCHAR(10)), ' \t\n\r') AS TOE_WALKING,
    TRIM(CAST(nearby_clinic.torticollis AS VARCHAR(10)), ' \t\n\r') AS TORTICOLLIS,
    TRIM(CAST(nearby_clinic.vertigo AS VARCHAR(10)), ' \t\n\r') AS VERTIGO,
    TRIM(CAST(nearby_clinic.vestibular AS VARCHAR(10)), ' \t\n\r') AS VESTIBULAR,
    TRIM(CAST(nearby_clinic.work_comp AS VARCHAR(10)), ' \t\n\r') AS WORK_COMP,
    TRIM(CAST(nearby_clinic.pt_providers AS VARCHAR(500)), ' \t\n\r') AS PT_PROVIDERS,
    TRIM(CAST(nearby_clinic.ot_providers AS VARCHAR(500)), ' \t\n\r') AS OT_PROVIDERS,
    TRIM(CAST(nearby_clinic.aquatic_therapy_providers AS VARCHAR(500)), ' \t\n\r') AS AQUATIC_THERAPY_PROVIDERS,
    TRIM(CAST(nearby_clinic.bells_palsy_providers AS VARCHAR(500)), ' \t\n\r') AS BELLS_PALSY_PROVIDERS,
    TRIM(CAST(nearby_clinic.blood_flow_restriction_providers AS VARCHAR(500)), ' \t\n\r') AS BLOOD_FLOW_RESTRICTION_PROVIDERS,
    TRIM(CAST(nearby_clinic.concussion_providers AS VARCHAR(500)), ' \t\n\r') AS CONCUSSION_PROVIDERS,
    TRIM(CAST(nearby_clinic.dry_needling_providers AS VARCHAR(500)), ' \t\n\r') AS DRY_NEEDLING_PROVIDERS,
    TRIM(CAST(nearby_clinic.functional_capacity_evaluation_providers AS VARCHAR(500)), ' \t\n\r') AS FUNCTIONAL_CAPACITY_EVALUATION_PROVIDERS,
    TRIM(CAST(nearby_clinic.lsvt_big_providers AS VARCHAR(500)), ' \t\n\r') AS LSVT_BIG_PROVIDERS,
    TRIM(CAST(nearby_clinic.lymphedema_pt_providers AS VARCHAR(500)), ' \t\n\r') AS LYMPHEDEMA_PT_PROVIDERS,
    TRIM(CAST(nearby_clinic.lymphedema_ot_providers AS VARCHAR(500)), ' \t\n\r') AS LYMPHEDEMA_OT_PROVIDERS,
    TRIM(CAST(nearby_clinic.mckenzie_method_providers AS VARCHAR(500)), ' \t\n\r') AS MCKENZIE_METHOD_PROVIDERS,
    TRIM(CAST(nearby_clinic.pelvic_floor_female_providers AS VARCHAR(500)), ' \t\n\r') AS PELVIC_FLOOR_FEMALE_PROVIDERS,
    TRIM(CAST(nearby_clinic.pelvic_floor_male_providers AS VARCHAR(500)), ' \t\n\r') AS PELVIC_FLOOR_MALE_PROVIDERS,
    TRIM(CAST(nearby_clinic.schroth_method_providers AS VARCHAR(500)), ' \t\n\r') AS SCHROTH_METHOD_PROVIDERS,
    TRIM(CAST(nearby_clinic.telehealth_providers AS VARCHAR(500)), ' \t\n\r') AS TELEHEALTH_PROVIDERS,
    TRIM(CAST(nearby_clinic.toe_walking_providers AS VARCHAR(500)), ' \t\n\r') AS TOE_WALKING_PROVIDERS,
    TRIM(CAST(nearby_clinic.torticollis_providers AS VARCHAR(500)), ' \t\n\r') AS TORTICOLLIS_PROVIDERS,
    TRIM(CAST(nearby_clinic.vertigo_providers AS VARCHAR(500)), ' \t\n\r') AS VERTIGO_PROVIDERS,
    TRIM(CAST(nearby_clinic.vestibular_providers AS VARCHAR(500)), ' \t\n\r') AS VESTIBULAR_PROVIDERS,
    TRIM(CAST(nearby_clinic.work_comp_providers AS VARCHAR(500)), ' \t\n\r') AS WORK_COMP_PROVIDERS
FROM nearby_clinics_stage_data src
INNER JOIN {{ ref('clinic_information')}} original_clinic
    ON src.clinic_cost_code = original_clinic.cost_code
INNER JOIN {{ ref('clinic_information')}} nearby_clinic
    ON src.nearby_clinic_clinic_cost_code = nearby_clinic.cost_code
ORDER BY src.title ASC, TRY_TO_DOUBLE(REPLACE(REPLACE(src.distance_by_time, ' min', ''), 's', '')) ASC
