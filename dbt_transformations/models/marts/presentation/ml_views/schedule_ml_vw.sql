{{ config(
    alias='SCHEDULE_ML_VW',
    materialized='view'
) }}

WITH ranked_rows AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY patient_code, case_number ORDER BY create_datetime DESC) AS row_num
    FROM
        {{ ref('rtp_ft_authorization') }}
),
filtered_auth as (
    SELECT
        *
    FROM
        ranked_rows
    WHERE
        row_num = 1
),

filtered_outcomes_system as (
    SELECT
        *
    from
        {{ ref('org_outcomes_system_export') }}
    where
        latest is not null
),

final_statuses as (
    SELECT 
        PATIENT_CODE,
        EPISODE_ID,
        MAX(DAY(START_TIME)) as LATEST_STATUS_DATE,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Neg Coping 4-item SF' THEN MEASURE end) as FINAL_SPARE_NEG_COPING,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Fear Avoidance 4-item SF' THEN MEASURE end) as FINAL_SPARE_FEAR_AVOIDANCE,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Neg Mood 4-item SF' THEN MEASURE END) AS FINAL_SPARE_NEG_MOOD
    FROM 
        {{ ref('outcomes_system_latestbackup') }}
    WHERE 
        1=1
    AND 
        CONTEXT = 'Status'
    AND
        START_TIME >= '2024-01-01'
    GROUP BY PATIENT_CODE, EPISODE_ID
),

initial_statuses as (
    SELECT
        PATIENT_CODE,
        EPISODE_ID,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Neg Coping 4-item SF' THEN MEASURE end) as INITIAL_SPARE_NEG_COPING,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Fear Avoidance 4-item SF' THEN MEASURE end) as INITIAL_SPARE_FEAR_AVOIDANCE,
        AVG(CASE WHEN NAME = 'OSPRO (SPARE) Neg Mood 4-item SF' THEN MEASURE END) AS INITIAL_SPARE_NEG_MOOD,
        SUM(CASE WHEN NAME = 'Level of Pain in Last 24 Hours' AND CHOICE_TEXT = '0 No Pain' THEN 0 WHEN NAME = 'Level of Pain in Last 24 Hours' AND CHOICE_TEXT = '10 Worst possible pain' THEN 10 WHEN NAME = 'Level of Pain in Last 24 Hours' AND CHOICE_TEXT NOT IN ('10 Worst possible pain','0 No Pain') THEN CHOICE_TEXT ELSE 0 END) AS INITIAL_PAIN_LEVEL
    FROM 
        {{ ref('outcomes_system_latestbackup') }}
    WHERE
        1=1
    AND 
        CONTEXT = 'Initial'
    AND
        START_TIME >= '2024-01-01'
    GROUP BY PATIENT_CODE, EPISODE_ID
)
 

select
    pat.birth_date as patient_birth_date,
    pat.city as patient_city,
    pat.code as patient_code,
    pat.create_date as patient_create_date,
    pat.employer_code,
    pat.ethnicity as patient_ethnicity,
    pat.financial_class_code as patient_financial_class_code,
    pat.id as patient_id,
    pat.marital_status_code as patient_marital_status_code,
    pat.marketing_referral_category_code,
    pat.preferred_language_code as patient_preferred_language,
    pat.race as patient_race,
    pat.referral_code as patient_referral_code,
    pat.sex_code as patient_sex_code,
    pat.state_code as patient_state_code,
    pat.status_code as patient_status_code,
    pat.status_effective_date as patient_status_effective_date,
    pat.treating_provider_code,
    pat.treatment_location_code,
    pat.zip as patient_zip,
    cas.billing_provider_code,
    cas.billing_referral_code,
    cas.care_end_date,
    cas.care_start_date,
    cas.conversion_poc_duration,
    cas.conversion_poc_frequency,
    cas.conversion_poc_frequency_type_code,
    cas.conversion_previous_visits,
    cas.description as case_description,
    cas.diagnosis_2_code,
    cas.diagnosis_3_code,
    cas.diagnosis_4_code,
    cas.diagnosis_1_code,
    cas.discharge_reason_code,
    cas.discipline_code,
    cas.guid as case_guid,
    cas.id as case_id,
    cas.injury_date,
    cas.key_provider_code,
    cas.location_code,
    cas.number as case_number,
    cas.reason_code as case_reason_code,
    cas.status_code as case_status_code,
    cas.surgery_date,
    cas.type_code as case_type_code,
    app.provider_code,
    app.check_in_datetime,
    app.check_out_datetime,
    app.datetime as appointment_datetime,
    app.guid as appointment_guid,
    app.history_action,
    app.history_action_datetime,
    app.history_action_user_code,
    app.id as appointment_id,
    app.is_history_record,
    app.length,
    app.location_code as appointment_location_code,
    app.reschedule_datetime,
    auth.active_start_date as auth_active_start_date,
    auth.allowed as auth_allowed,
    auth.assignee_code,
    auth.create_datetime as auth_create_datetime,
    auth.create_user_code as auth_create_user_code,
    auth.end_date as auth_end_date,
    auth.guid as auth_guid,
    auth.history_guid as auth_history_guid,
    auth.id as auth_id,
    auth.insurance_guid,
    auth.is_simple_auth,
    auth.modify_datetime as auth_modify_datetime,
    auth.modify_user_code as auth_modify_user_code,
    auth.next_activity_date as auth_next_activity_date,
    auth.number as auth_number,
    auth.pending_start_date as auth_pending_start_date,
    auth.received_date as auth_received_date,
    auth.remaining as auth_remaining,
    auth.remaining_visits as auth_remaining_visits,
    auth.requested_visits as auth_requested_visits,
    auth.request_date as auth_request_date,
    auth.scheduled_visits as auth_scheduled_visits,
    auth.start_date as auth_start_date,
    auth.status as auth_status,
    auth.sub_status_code as auth_sub_status_code,
    auth.tracking_type as auth_tracking_type,
    auth.unposted_visits as auth_unposted_visits,
    auth.used as auth_used,
    outcomes_system.assessment_section,
    outcomes_system.avg_satisfaction,
    outcomes_system.dischargefsscore,
    outcomes_system.episode_duration,
    outcomes_system.outcomes_system_index,
    outcomes_system.goal,
    outcomes_system.id as outcomes_system_id,
    outcomes_system.latest,
    outcomes_system.mcii,
    outcomes_system.mdc,
    outcomes_system.physicalfschange,
    outcomes_system.report_id,
    outcomes_system.report_type,
    outcomes_system.riskadjoutcomes_system,
    outcomes_system.score,
    outcomes_system.survey_completed,
    outcomes_system.survey_started,
    outcomes_system.visits_per_episode,
    vis.active_poc_duration,
    vis.active_poc_end_date,
    vis.active_poc_frequency,
    vis.active_poc_frequency_type_code,
    vis.active_poc_start_date,
    vis.active_poc_total,
    vis.active_poc_used,
    vis.appointment_type_code,
    vis.assignee_user_code,
    vis.billable_minutes,
    vis.billed,
    vis.copay,
    vis.correction_of_guid,
    vis.expected,
    vis.guid as visit_guid,
    vis.id as visit_id,
    vis.in_datetime,
    vis.is_amended,
    vis.is_in_billing_review,
    vis.is_limber_created,
    vis.is_no_service_ticket,
    vis.is_no_visit,
    vis.minutes,
    vis.non_billable_minutes,
    vis.note_type,
    vis.out_datetime,
    vis.pain_best_1,
    vis.pain_worst_1,
    vis.parent_guid,
    vis.poc_total,
    vis.poc_used,
    vis.posting_date,
    vis.sign_user_code,
    vis.template_code as visit_template_code,
    vis.timebased_activity_guid,
    vis.units,
    vis.untimed_minutes,
    led.charges_billed,
    led.charges_expected,
    led.payments,
    led.adjustments,
    led.fully_adjudicated,
    led.has_manual,
    led.has_active,
    led.has_passive,
    led.has_re_evaluation,
    led.has_other_treatments,
    led.manual_utilization_percentage,
    led.active_utilization_percentage,
    led.passive_utilization_percentage,
    led.re_evaluation_utilization_percentage,
    led.other_treatments_utilization_percentage,
    led.curr_primary_fc,
    led.curr_primary_ins_code,
    led.curr_primary_name,
    led.curr_secondary_fc,
    led.curr_secondary_ins_code,
    led.curr_secondary_name,
    led.charge_units,
    led.visit_iter,
    led.a_primary_payor,
    led.b_secondary_payor,
    led.c_tertiary_payor,
    (led.C_TERTIARY_PAYOR + led.D_ATTORNEY_PAYOR + led.E_EMPLOYER_PAYOR + led.F_SPECIAL_PRIMARY_PAYOR + led.G_SPECIAL_SECONDARY_PAYOR + led.H_CAPITATION_CAP_PAYOR + led.J_QUATERNARY_PAYOR + led.M_MEDICAL_RECORDS_REQUES_PAYOR + led.N_CROSSING_TAX_IDS_PAYOR + led.O_ONLINE_PAYMENTS_PAYOR + led.OTHER_PAYOR + led.S_SOCIAL_SECURITY_DISAB_PAYOR + led.T_TEMPORARY_PAYOR + led.U_UNAPPLIED_PAYOR + led.X_INVALID_PRIMARY_PAYOR + led.Y_INVALID_SECONDARY_PAYOR + led.Z_INVALID_OTHER_PAYOR) as all_other_payors,
    outcomes_system_lb.episode_id,
    outcomes_system_lb.initial_survey_physical_functional_status_score,
    outcomes_system_lb.predicted_duration,
    CAST(outcomes_system_lb.START_TIME as DATE) as DOS,
    outcomes_system_lb.CARE_TYPE_DESCRIPTION,
    outcomes_system_lb.BODY_PART_DESCRIPTION,
    outcomes_system_lb.IMPAIRMENT_CATEGORY_DESCRIPTION,
    outcomes_system_lb.OUTCOMES_SYSTEM_PREDICTED_GOAL_SCORE,
    outcomes_system_lb.BMI,
    outcomes_system_lb.NUMBER_OF_TOTAL_COMORBIDITIES,
    (outcomes_system_lb.ANGINA + outcomes_system_lb.CONGESTIVE_HEART_FAILURE + outcomes_system_lb.HEART_ATTACK + outcomes_system_lb.HIGH_BLOOD_PRESSURE + outcomes_system_lb.PERIPHERAL_VASCULAR_DISEASE + outcomes_system_lb.PACE_MAKER) as CARDIAC_CONDITION,
    (outcomes_system_lb.ASTHMA + outcomes_system_lb.CHRONIC_OBSTRUCTIVE_PULMONARY_DISEASE) AS RESPIRATORY_CONDITION,
    (outcomes_system_lb.STROKE + outcomes_system_lb.SEIZURE + outcomes_system_lb.HEADACHES + outcomes_system_lb.SLEEP_DYSFUNCTION + outcomes_system_lb.NEUROLOGICAL_DISEASE) AS NEUROLOGICAL_CONDITION,
    (outcomes_system_lb.ARTHRITIS + outcomes_system_lb.OSTEOPOROSIS + outcomes_system_lb.BACK_PAIN) AS MUSCLE_CONDITION,
    (outcomes_system_lb.DIABETES_TYPE_I_OR_II + outcomes_system_lb.OBESITY) AS METABOLIC_CONDITION,
    (outcomes_system_lb.GASTROINTESTINAL_DISEASE) as GI_CONDITION,
    (outcomes_system_lb.VISUAL_IMPAIRMENT + outcomes_system_lb.HEARING_IMPAIRMENT) AS SENSORY_CONDITION,
    (outcomes_system_lb.KIDNEY_BLADDER_PROSTATE_OR_URINATION + outcomes_system_lb.INCONTINENCE) AS UROLOGICAL_CONDITION,
    (outcomes_system_lb.ANXIETY_OR_PANIC_DISORDERS + outcomes_system_lb.DEPRESSION) AS MENTAL_HEALTH_CONDITION,
    (outcomes_system_lb.HEPATITIS_AIDS) AS INFECTIOUS_CONDITION,
    (outcomes_system_lb.CANCER) AS CANCER_CONDITION,
    (outcomes_system_lb.OTHER_DISORDERS + outcomes_system_lb.ALLERGIES + outcomes_system_lb.PREVIOUS_ACCIDENTS + outcomes_system_lb.PRIOR_SURGERY + outcomes_system_lb.PROSTHESIS_OR_IMPLANTS) as OTHER_CONDTION,
    fstat.FINAL_SPARE_NEG_COPING,
    fstat.FINAL_SPARE_FEAR_AVOIDANCE,
    fstat.FINAL_SPARE_NEG_MOOD,
    istat.INITIAL_SPARE_NEG_COPING,
    istat.INITIAL_SPARE_FEAR_AVOIDANCE,
    istat.INITIAL_SPARE_NEG_MOOD,
    istat.INITIAL_PAIN_LEVEL
from
    {{ ref('rtp_dm_patient') }} pat
left join
    {{ ref('rtp_ft_case') }} cas
    on
        cas.patient_code = pat.code
left join
    {{ ref('rtp_ft_appointment') }} app
    on
        app.patient_code = pat.code
        and
        app.case_number = cas.number
left join
    filtered_auth auth
    on
        auth.patient_code = pat.code
        and
        auth.case_number = cas.number
left join
    filtered_outcomes_system outcomes_system
    on
        outcomes_system.case_index = cas.guid
left join
    {{ ref('rtp_ft_visit') }} vis
    on
        vis.service_datetime = app.datetime
    and
        vis.patient_code = pat.code
left join
    {{ ref('ledger_charge_visit_agg') }} led
    on
        led.ticket_index = vis.guid
left join
    {{ ref('outcomes_system_latestbackup') }} outcomes_system_lb
    on
        outcomes_system_lb.patient_code = pat.code
    and
        outcomes_system_lb.episode_id = outcomes_system.episode_id
left join
    initial_statuses istat
    on
        istat.patient_code = pat.code
    and
        istat.episode_id = outcomes_system.episode_id
left join
    final_statuses fstat
    on
        fstat.patient_code = pat.code
    and
        fstat.episode_id = outcomes_system.episode_id
where outcomes_system_lb.context = 'Initial'