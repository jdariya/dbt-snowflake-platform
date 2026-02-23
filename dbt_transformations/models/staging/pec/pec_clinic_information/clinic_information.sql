
{{ config(alias='PEC_CLINIC_INFORMATION') }}

WITH clinic_info_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_CLINIC_INFORMATION")}}
    WHERE
       clinic_cost_code IS NOT NULL AND
       clinic_name IS NOT NULL AND
       _fivetran_deleted = FALSE
),

clinic_scheduling_stage_data AS (
    SELECT
        *
    FROM
        {{source('PEC_REGIONAL_ONBOARDING_DATA', "MASTER_CLINIC_LISTS_SCHEDULING")}}
    WHERE
        _fivetran_deleted = FALSE
)

SELECT
    TRIM(CAST(src.clinic_cost_code AS VARCHAR(256)), ' \t\n\r') AS COST_CODE,
    TRIM(CAST(src.clinic_name AS VARCHAR(256)), ' \t\n\r') AS CLINIC_TITLE,
    TRIM(CAST(src.phonetic_pronunciation AS VARCHAR(256)), ' \t\n\r') AS PHONETIC_PRONUNCIATION,
    TRIM(CAST(src.clinic_ehr_system_code AS VARCHAR(256)), ' \t\n\r') AS CLINIC_EHR_SYSTEM_CODE,
    TRIM(CAST(src.current_brand AS VARCHAR(256)), ' \t\n\r') AS CURRENT_BRAND,
    TRIM(CAST(src.address AS VARCHAR(256)), ' \t\n\r') AS ADDRESS,
    TRIM(CAST(src.landmarks AS VARCHAR(256)), ' \t\n\r') AS LANDMARKS,
    TRIM(CAST(src.region AS VARCHAR(256)), ' \t\n\r') AS REGION,
    TRIM(CAST(src.territory AS VARCHAR(256)), ' \t\n\r') AS TERRITORY,
    TRIM(CAST(src.open_days_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_DAYS_OF_OPERATION,
    TRIM(CAST(src.open_hours_of_operation AS VARCHAR(256)), ' \t\n\r') AS OPEN_HOURS_OF_OPERATION,
    TRIM(CAST(src.patient_parking AS VARCHAR(256)), ' \t\n\r') AS PATIENT_PARKING,
    TRIM(CAST(src.wheelchair_access_details AS VARCHAR(256)), ' \t\n\r') AS WHEELCHAIR_ACCESS,
    TRIM(CAST(src.pool_on_site AS VARCHAR(256)), ' \t\n\r') AS POOL_ON_SITE,
    TRIM(CAST(src.allows_walk_ins AS VARCHAR(256)), ' \t\n\r') AS ALLOWS_WALK_INS,
    TRIM(CAST(src.transportation_provided AS VARCHAR(256)), ' \t\n\r') AS TRANSPORTATION_PROVIDED,
    TRIM(CAST(src.main_number AS VARCHAR(256)), ' \t\n\r') AS MAIN_NUMBER,
    REGEXP_REPLACE(TRIM(CAST(src.main_number AS VARCHAR(256)), ' \t\n\r'), '[ \\.\\(\\)-]', '') AS CLEAN_NUMBER,
    TRIM(CAST(src.fax_number AS VARCHAR(256)), ' \t\n\r') AS FAX_NUMBER,
    TRIM(CAST(src.website AS VARCHAR(256)), ' \t\n\r') AS WEBSITE,
    TRIM(CAST(src.internal_group_email_address AS VARCHAR(256)), ' \t\n\r') AS INTERNAL_GROUP_EMAIL_ADDRESS,
    TRIM(CAST(src.pricing_promotions_only_private_ AS FLOAT), ' \t\n\r') AS IE_PRICING,
    TRIM(CAST(src.pricing_promotions_only_private_0 AS FLOAT), ' \t\n\r') AS DV_PRICING,
    REPLACE(TRIM(CAST(src.not_accepted_insurance AS VARCHAR(20000)), ' \t\n\r'), '\n\n', '\n') AS NOT_ACCEPTED_INSURANCE,
    TRIM(CAST(sch.ie_blocks AS VARCHAR(10)), ' \t\n\r') AS IE_BLOCKS,
    TRIM(CAST(sch.ie_duration AS VARCHAR(50)), ' \t\n\r') AS IE_DURATION,
    TRIM(CAST(sch.ie_schedule_time_white_space AS VARCHAR(100)), ' \t\n\r') AS IE_SCHEDULE_TIME_WHITE_SPACE,
    TRIM(CAST(srv.pt AS VARCHAR(10)), ' \t\n\r') AS PT,
    TRIM(CAST(srv.ot AS VARCHAR(10)), ' \t\n\r') AS OT,
    TRIM(CAST(srv.aquatic_therapy AS VARCHAR(10)), ' \t\n\r') AS AQUATIC_THERAPY,
    TRIM(CAST(srv.bells_palsy AS VARCHAR(10)), ' \t\n\r') AS BELLS_PALSY,
    TRIM(CAST(srv.blood_flow_restriction AS VARCHAR(10)), ' \t\n\r') AS BLOOD_FLOW_RESTRICTION,
    TRIM(CAST(srv.concussion AS VARCHAR(10)), ' \t\n\r') AS CONCUSSION,
    TRIM(CAST(srv.dry_needling AS VARCHAR(10)), ' \t\n\r') AS DRY_NEEDLING,
    TRIM(CAST(srv.functional_capacity_evaluation AS VARCHAR(10)), ' \t\n\r') AS FUNCTIONAL_CAPACITY_EVALUATION,
    TRIM(CAST(srv.lsvt_big AS VARCHAR(10)), ' \t\n\r') AS LSVT_BIG,
    TRIM(CAST(srv.lymphedema_pt AS VARCHAR(10)), ' \t\n\r') AS LYMPHEDEMA_PT,
    TRIM(CAST(srv.lymphedema_ot AS VARCHAR(10)), ' \t\n\r') AS LYMPHEDEMA_OT,
    TRIM(CAST(srv.mckenzie_method AS VARCHAR(10)), ' \t\n\r') AS MCKENZIE_METHOD,
    TRIM(CAST(srv.pelvic_floor_female AS VARCHAR(10)), ' \t\n\r') AS PELVIC_FLOOR_FEMALE,
    TRIM(CAST(srv.pelvic_floor_male AS VARCHAR(10)), ' \t\n\r') AS PELVIC_FLOOR_MALE,
    TRIM(CAST(srv.schroth_method AS VARCHAR(10)), ' \t\n\r') AS SCHROTH_METHOD,
    TRIM(CAST(srv.telehealth AS VARCHAR(10)), ' \t\n\r') AS TELEHEALTH,
    TRIM(CAST(srv.toe_walking AS VARCHAR(10)), ' \t\n\r') AS TOE_WALKING,
    TRIM(CAST(srv.torticollis AS VARCHAR(10)), ' \t\n\r') AS TORTICOLLIS,
    TRIM(CAST(srv.vertigo AS VARCHAR(10)), ' \t\n\r') AS VERTIGO,
    TRIM(CAST(srv.vestibular AS VARCHAR(10)), ' \t\n\r') AS VESTIBULAR,
    TRIM(CAST(srv.work_comp AS VARCHAR(10)), ' \t\n\r') AS WORK_COMP,
    TRIM(CAST(srv.pt_providers AS VARCHAR(500)), ' \t\n\r') AS PT_PROVIDERS,
    TRIM(CAST(srv.ot_providers AS VARCHAR(500)), ' \t\n\r') AS OT_PROVIDERS,
    TRIM(CAST(srv.aquatic_therapy_providers AS VARCHAR(500)), ' \t\n\r') AS AQUATIC_THERAPY_PROVIDERS,
    TRIM(CAST(srv.bells_palsy_providers AS VARCHAR(500)), ' \t\n\r') AS BELLS_PALSY_PROVIDERS,
    TRIM(CAST(srv.blood_flow_restriction_providers AS VARCHAR(500)), ' \t\n\r') AS BLOOD_FLOW_RESTRICTION_PROVIDERS,
    TRIM(CAST(srv.concussion_providers AS VARCHAR(500)), ' \t\n\r') AS CONCUSSION_PROVIDERS,
    TRIM(CAST(srv.dry_needling_providers AS VARCHAR(500)), ' \t\n\r') AS DRY_NEEDLING_PROVIDERS,
    TRIM(CAST(srv.functional_capacity_evaluation_providers AS VARCHAR(500)), ' \t\n\r') AS FUNCTIONAL_CAPACITY_EVALUATION_PROVIDERS,
    TRIM(CAST(srv.lsvt_big_providers AS VARCHAR(500)), ' \t\n\r') AS LSVT_BIG_PROVIDERS,
    TRIM(CAST(srv.lymphedema_pt_providers AS VARCHAR(500)), ' \t\n\r') AS LYMPHEDEMA_PT_PROVIDERS,
    TRIM(CAST(srv.lymphedema_ot_providers AS VARCHAR(500)), ' \t\n\r') AS LYMPHEDEMA_OT_PROVIDERS,
    TRIM(CAST(srv.mckenzie_method_providers AS VARCHAR(500)), ' \t\n\r') AS MCKENZIE_METHOD_PROVIDERS,
    TRIM(CAST(srv.pelvic_floor_female_providers AS VARCHAR(500)), ' \t\n\r') AS PELVIC_FLOOR_FEMALE_PROVIDERS,
    TRIM(CAST(srv.pelvic_floor_male_providers AS VARCHAR(500)), ' \t\n\r') AS PELVIC_FLOOR_MALE_PROVIDERS,
    TRIM(CAST(srv.schroth_method_providers AS VARCHAR(500)), ' \t\n\r') AS SCHROTH_METHOD_PROVIDERS,
    TRIM(CAST(srv.telehealth_providers AS VARCHAR(500)), ' \t\n\r') AS TELEHEALTH_PROVIDERS,
    TRIM(CAST(srv.toe_walking_providers AS VARCHAR(500)), ' \t\n\r') AS TOE_WALKING_PROVIDERS,
    TRIM(CAST(srv.torticollis_providers AS VARCHAR(500)), ' \t\n\r') AS TORTICOLLIS_PROVIDERS,
    TRIM(CAST(srv.vertigo_providers AS VARCHAR(500)), ' \t\n\r') AS VERTIGO_PROVIDERS,
    TRIM(CAST(srv.vestibular_providers AS VARCHAR(500)), ' \t\n\r') AS VESTIBULAR_PROVIDERS,
    TRIM(CAST(srv.work_comp_providers AS VARCHAR(500)), ' \t\n\r') AS WORK_COMP_PROVIDERS
FROM clinic_info_stage_data src
LEFT JOIN {{ ref('clinic_complete_services')}} srv
    ON srv.cost_code = src.clinic_cost_code
LEFT JOIN clinic_scheduling_stage_data sch
    ON sch.clinic_cost_code = src.clinic_cost_code
ORDER BY src.clinic_name ASC
