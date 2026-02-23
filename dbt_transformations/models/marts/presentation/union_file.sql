{{ config(materialized='view') }}


(SELECT id FROM {{ref('rtp_dm_adjustment')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_adjustment_bad_debt_grouping_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_cancel')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_flag')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_resource')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type_additional')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type_grouping')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_authorization_sub_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_bill')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_reason')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_speciality')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_charge_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_charge')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_claim_grouping_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_claim_status_level')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_company')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_contact')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_copay_template')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_county_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_custom_table_value')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_customer')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_diagnosis')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_discharge_reason')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_discipline')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_employer')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_escalation_target_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_financial_class')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_extended')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_source')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_grouping_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_frequency_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_insurance_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_insurance')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey_stage')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_ledger_entry')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_setup')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_marketing_referral_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_medbridge_patient')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_mips_reporting')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_patient_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_patient')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_payment')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_place_of_service')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider_category')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider_setup')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_reason_mapping')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_reason')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral_group')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral_notification')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_remote_therapeutic_monitoring_enrollment_decline_reason')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_sex')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_specialty')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_subscriber_relationship')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_suppress')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_task')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_template')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_transfer')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user_setup')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_verify_benefits_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_cancel')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_create')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_resource')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization_detail')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_billbar')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_budget_goals_location')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_budget_goals_provider')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_case_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_case')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_claim_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_claim')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_contact')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_document')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_emr_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_end_of_day')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_follow_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_follow')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_outcomes_system_score_summaries')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_outcomes_system')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_additional')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_charge_diagnosis')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_charge')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_new')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_mips')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_nps')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_past_medical_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_insurance')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_payment_agreement')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_questionnaire')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_provider_schedule')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_remote_therapeutic_monitoring_enrollment')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_survey_comment')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_task')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_therapy_benefit_verification')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_timebased_activity')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_hris_system_location')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_hris_system_provider')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_appointment_visit')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_case_payor')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_charge_billbar')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_visit_payor')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_visit_payor')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user_rights')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_intake')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_case_intake')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_intake_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_grouping_secondary_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_pedi_cat_test_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_extended_mapping')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_adjustment_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_adjustment_bad_debt_grouping_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_cancel_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_flag_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_resource_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type_additional_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_appointment_type_grouping_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_authorization_sub_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_bill_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_reason_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_speciality_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_case_type_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_charge_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_charge_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_claim_grouping_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_claim_status_level_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_company_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_contact_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_copay_template_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_county_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_custom_table_value_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_customer_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_diagnosis_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_discharge_reason_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_discipline_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_employer_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_escalation_target_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_financial_class_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_extended_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_source_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_grouping_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_frequency_type_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_insurance_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_insurance_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey_stage_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey_type_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_journey_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_ledger_entry_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_setup_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_location_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_marketing_referral_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_medbridge_patient_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_mips_reporting_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_patient_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_patient_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_payment_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_place_of_service_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider_category_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider_setup_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_provider_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_reason_mapping_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_reason_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral_group_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral_notification_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_referral_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_remote_therapeutic_monitoring_enrollment_decline_reason_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_sex_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_specialty_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_subscriber_relationship_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_suppress_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_task_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_template_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_transfer_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user_setup_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_verify_benefits_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_aba_utilization_i00255')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_aba_utilization_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_cancel_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_create_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_resource_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_appointment_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization_detail_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization_history_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_authorization_history_hist')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_billbar_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_budget_goals_location_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_budget_goals_provider_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_case_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_case_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_claim_history_hist')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_claim_history_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_contact_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_document_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_emr_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_end_of_day')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_follow_history_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_follow_history_hist')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_outcomes_system_score_summaries_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_outcomes_system_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey_history_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_journey_history_hist')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_additional_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_charge_diagnosis_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_charge_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_ledger_new_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_mips_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_nps_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_past_medical_history_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_insurance_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_payment_agreement_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_questionnaire_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_provider_schedule_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_remote_therapeutic_monitoring_enrollment_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_survey_comment_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_task_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_therapy_benefit_verification_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_timebased_activity_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_hris_system_location_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_hris_system_provider_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_appointment_visit_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_case_payor_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_charge_billbar_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_visit_payor_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_user_rights_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_patient_intake_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_case_intake_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_intake_status_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_grouping_secondary_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_pedi_cat_test_i00255_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_follow_extended_mapping_history')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_aiscribe_data')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_goal')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_long_term_goal')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_long_term_goal_text')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_servicebased_activity')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_lk_charge_authorization')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_functional_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_visit_pain_rating')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_credentialing')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_ft_credentialing_tracking')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_credentialing_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('rtp_dm_credentialing_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('bridge_other_contact')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('bridge_patient_alert_triggers')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('bridge_tags')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('bridge_task_assignees')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('bridge_task_followers')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_adjustment_reasons')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_aging_bucket')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_auth_detail')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_bodypart')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_calendar')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_case_status')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_cpt_code_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_diagnosis')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_discharge_reason')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_facility')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_guarantors')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_insurance_detail')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_other_contact')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_patient_alert_triggers_group')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_patient_alert_triggers')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_patient_insurance')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_patients')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_payers')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_place_of_service')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_provider')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_referral_source')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_referring_provider')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_related_cause')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_remark_codes')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_remittance_claim_status_codes')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_tag_group')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_tags')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_user')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_visit_source')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('dim_visit_type')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_ar_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_auth_detail_events')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_blocked_cpt_code_rules')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_capacity')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_case_custom_input_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_case')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_cash_allocation_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_claim')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_closed_period_reporting_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_code_utilization')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_daily_case_status_snapshot')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_daily_plan_of_care_compliance_snapshot')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_deleted_visit_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_document_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_flr_surveys')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_individual_charges')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_notes_comments')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_online_reviews')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_online_scheduling')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_alerts')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_applied_amounts')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_collections')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_credits')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_medicare_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_patient_statement_generation_events')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_survey')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_task_management_details')}} LIMIT 1)
UNION ALL
(SELECT id FROM {{ref('fact_visit')}} LIMIT 1)
