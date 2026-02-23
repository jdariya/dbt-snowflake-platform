{{ config(alias='ledger_charge') }}
WITH presentation_data AS (
    select	 	
		 lgr.patient_number	
		,lgr.service_date	
		,lgr.case_code	
		,lgr.case_code_prefix	
		,lgr.cpt	
		,lgr.emr_charge_code	
		,lgr.charge_index	
		,lgr.charge_posting_date	
		,lgr.charge_entry_date	
		,lgr.category_when_posted	
		,lgr.category_currently	
		,lgr.first_billed_financial_class	
		,lgr.first_billed_insurance_code	
		,lgr.first_billed_insurance_resp_code
		,vis.primary_insurance_name as primary_insurance_name
		,vis.primary_financial_class	
		,vis.primary_insurance_code	
		,vis.primary_bill_code	
		,vis.secondary_insurance_name as secondary_insurance_name
		,vis.secondary_financial_class	
		,vis.secondary_insurance_code	
		,vis.secondary_bill_code	
		,lgr.current_financial_class	
		,lgr.current_insurance_code	
		,lgr.current_insurance_resp_code	
		,lgr.charge_modifier_1	
		,lgr.charge_modifier_2	
		,lgr.charge_modifier_3	
		,lgr.charge_modifier_4	
		,lgr.charge_modifier_5	
		,lgr.charge_modifier_6	
		,lgr.diagnosis_code_1	
		,lgr.diagnosis_code_2	
		,lgr.diagnosis_code_3	
		,lgr.diagnosis_code_4	
		,lgr.charge_place_of_service	
		,lgr.charges_billed_amt	
		,lgr.charges_expected_amt	
		,lgr.charge_units	
		,lgr.total_rvu	
		,lgr.charge_count	
		,lgr.visit_by_dos_case_doc	
		,lgr.adjustment_amt	
		,lgr.adjustment_amt_throughLock
		,lgr.payment_amt	
		,lgr.payment_amt_throughLock
		,lgr.charge_balance_by_expected	
		,lgr.charge_balance_by_expected_throughLock
		,lgr.fully_adjudicated
		,lgr.fully_adjudicated_throughLock	
		,lgr.new_patient	
		,lgr.location_code	
		,lgr.rendering_provider_code	
		,lgr.billing_provider_code	
		,lgr.referring_provider_code	
		,lgr.appointment_type_code	
		,lgr.charge_last_pay_adj_date	
		,lgr.ticket_index	
		,lgr.orig_ticket_index	
		,lgr.Ledger_Lock_Date
  from	{{ ref('ledger_src') }} lgr	
		left join {{ ref('visit_insur_src') }} vis	
			on lgr.ticket_index = vis.visit_guid	
)

SELECT
    *
FROM
    presentation_data