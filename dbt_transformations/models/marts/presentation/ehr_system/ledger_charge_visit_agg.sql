{{ config(alias='ledger_charge_visit_agg') }}

WITH unique_provider AS (
  SELECT distinct 
      prov.code, 
      prov.name
  FROM 
      {{ ref('rtp_dm_provider') }} prov
),

treatment_category AS (
  SELECT cpt.DOS, 
         cpt.PAT_NUM, 
         cpt.TICKET_INDEX,
         cpt.CASE_CODE,
         MAX(CASE WHEN IS_IE = TRUE THEN TRUE ELSE FALSE END) AS HAS_IE,
         MAX(CASE WHEN IS_MANUAL = TRUE THEN TRUE ELSE FALSE END) AS HAS_MANUAL,
         MAX(CASE WHEN IS_ACTIVE = TRUE THEN TRUE ELSE FALSE END) AS HAS_ACTIVE,
         MAX(CASE WHEN IS_PASSIVE = TRUE THEN TRUE ELSE FALSE END) AS HAS_PASSIVE,
         MAX(CASE WHEN IS_RE_EVALUATION = TRUE THEN TRUE ELSE FALSE END) AS HAS_RE_EVALUATION,
         MAX(CASE WHEN IS_OTHER_TREATMENTS = TRUE THEN TRUE ELSE FALSE END) AS HAS_OTHER_TREATMENTS,
         SUM(CASE WHEN IS_MANUAL = TRUE THEN UTILIZATION_PERCENTAGE ELSE 0 END) AS MANUAL_UTILIZATION_PERCENTAGE,        
         SUM(CASE WHEN IS_ACTIVE = TRUE THEN UTILIZATION_PERCENTAGE ELSE 0 END) AS ACTIVE_UTILIZATION_PERCENTAGE,  
         SUM(CASE WHEN IS_PASSIVE = TRUE THEN UTILIZATION_PERCENTAGE ELSE 0 END) AS PASSIVE_UTILIZATION_PERCENTAGE,      
         SUM(CASE WHEN IS_RE_EVALUATION = TRUE THEN UTILIZATION_PERCENTAGE ELSE 0 END) AS RE_EVALUATION_UTILIZATION_PERCENTAGE,
         SUM(CASE WHEN IS_OTHER_TREATMENTS = TRUE THEN UTILIZATION_PERCENTAGE ELSE 0 END) AS OTHER_TREATMENTS_UTILIZATION_PERCENTAGE
  FROM {{ ref('ledger_charge_cpt_visit_detail') }} cpt
  GROUP BY cpt.DOS, cpt.PAT_NUM, cpt.TICKET_INDEX, cpt.CASE_CODE
),

visit_payment_breakdown_by_payor AS (
  SELECT orig_ticket_index as visit_guid,
         patient_code, 
         service_date, 
         case_number, 
         SUM(CASE 
             WHEN l.insurance_bill_code = 'A' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS A_Primary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'B' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS B_Secondary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'C' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS C_Tertiary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'D' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS D_Attorney_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'E' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS E_Employer_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'F' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS F_Special_Primary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'G' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS G_Special_Secondary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'H' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS H_Capitation_CAP_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'J' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS J_Quaternary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'M' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS M_Medical_Records_Reques_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'N' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS N_Crossing_Tax_IDs_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'O' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS O_Online_Payments_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'P' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS P_Patient_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'S' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS S_Social_Security_Disab_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'T' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS T_Temporary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'U' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS U_Unapplied_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'X' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS X_Invalid_Primary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'Y' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS Y_Invalid_Secondary_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code = 'Z' AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS Z_Invalid_Other_Payor,
         SUM(CASE 
             WHEN l.insurance_bill_code NOT IN ('J','D','E','S','T','G','O','M','F','U','H','A','X','Y','Z','B','N','P','C') AND l.entry_code = 'P' AND l.apply_to_charge_guid IS NOT NULL 
             THEN ROUND((l.credit_amount + l.debit_amount) * -1.00, 2) 
             ELSE 0.00 
         END) AS OTHER_PAYOR
  FROM {{ ref('ledger_original') }} l
  GROUP BY 
         l.orig_ticket_index,
         patient_code, 
         service_date, 
         case_number
  ORDER BY service_date
),

presentation_data AS (
  SELECT 
      CAST(chga.ticket_index AS VARCHAR(20)) AS ticket_index, 
      CAST(chga.service_date AS DATE) AS DOS, 
      CAST(chga.patient_number AS VARCHAR(25)) AS Pat_Num, 
      CAST(MAX(chga.case_code) AS VARCHAR(5)) AS Case_Code, 
      CAST(MAX(l.region) AS VARCHAR(80)) AS Location_Region, 
      CAST(MAX(loc.name) AS VARCHAR(80)) AS Location_Name, 
      CAST(MAX(loc.code) AS VARCHAR(5)) AS Loc_Code,
      CAST(MAX(chga.diagnosis_code_1) AS VARCHAR) AS diagnosis_code_1,
      CAST(MAX(chga.diagnosis_code_2) AS VARCHAR) AS diagnosis_code_2,
      CAST(MAX(chga.diagnosis_code_3) AS VARCHAR) AS diagnosis_code_3,
      CAST(MAX(chga.diagnosis_code_4) AS VARCHAR) AS diagnosis_code_4,
      CAST(SUM(chga.charge_count) AS SMALLINT) AS Charge_Count, 
      COALESCE(MAX(priFc.name), 'Self Pay')::VARCHAR(50) AS Curr_Primary_FC,
      CAST(MAX(chga.primary_insurance_code) AS VARCHAR(5)) AS Curr_Primary_Ins_Code, 
      CAST(MAX(chga.primary_insurance_name) AS VARCHAR(80)) AS Curr_Primary_Name, 
      CAST(MAX(secFc.name) AS VARCHAR(50)) AS Curr_Secondary_FC, 
      CAST(MAX(chga.secondary_insurance_code) AS VARCHAR(5)) AS Curr_Secondary_Ins_Code,
      CAST(MAX(chga.secondary_insurance_name) AS VARCHAR(80)) AS Curr_Secondary_Name, 
      CAST(SUM(chga.charges_billed_amt) AS DECIMAL(18,2)) AS Charges_Billed, 
      CAST(SUM(chga.charges_expected_amt) AS DECIMAL(18,2)) AS Charges_Expected, 
      CAST(SUM(chga.payment_amt) AS DECIMAL(18,2)) AS Payments, 
      CAST(SUM(chga.adjustment_amt) AS DECIMAL(18,2)) AS Adjustments, 
      CAST(CASE WHEN ROUND(SUM(chga.fully_adjudicated),2) = ROUND(SUM(chga.charge_count),2) OR ROUND(SUM(charge_balance_by_expected),2) = 0 THEN 1 ELSE 0 END AS BOOLEAN) AS Fully_Adjudicated,
      CAST(SUM(chga.charge_units) AS DECIMAL(10,2)) AS Charge_Units, 
      CAST(MAX(prov.name) AS VARCHAR(120)) AS Provider_Name, 
      CAST(MAX(chga.rendering_provider_code) AS VARCHAR(5)) AS Provider_Code, 
      CAST(SUM(chga.charge_balance_by_expected) AS DECIMAL(18,2)) AS Balance, 
      CAST(SUM(chga.visit_by_dos_case_doc) AS SMALLINT) AS Visit_Iter,
      CAST(MAX(appointment_type_code) AS VARCHAR(120)) AS appt_code
  FROM 
    {{ ref('ledger_charge_src') }} AS chga
  LEFT JOIN {{ ref('rtp_dm_location') }} AS loc ON loc.code = chga.location_code
  LEFT JOIN {{ ref('rtp_dm_location_i00255') }} l ON l.code = chga.location_code
  LEFT JOIN {{ ref('rtp_dm_financial_class') }} AS priFC ON priFC.CODE = chga.primary_financial_class
  LEFT JOIN {{ ref('rtp_dm_financial_class') }} AS secFC ON secFC.CODE = chga.secondary_financial_class
  LEFT JOIN unique_provider AS prov ON prov.CODE = chga.rendering_provider_code
  GROUP BY chga.service_date, chga.patient_number, chga.ticket_index
)

SELECT 
  p.*, 
  t.NAME AS APPT_TYPE_NAME,
  cat.HAS_IE,
  cat.HAS_MANUAL,
  cat.HAS_ACTIVE,
  cat.HAS_PASSIVE,
  cat.HAS_RE_EVALUATION,
  cat.HAS_OTHER_TREATMENTS,
  cat.MANUAL_UTILIZATION_PERCENTAGE,        
  cat.ACTIVE_UTILIZATION_PERCENTAGE,    
  cat.PASSIVE_UTILIZATION_PERCENTAGE,  
  cat.RE_EVALUATION_UTILIZATION_PERCENTAGE,
  cat.OTHER_TREATMENTS_UTILIZATION_PERCENTAGE,
  payor.A_Primary_Payor,
  payor.B_Secondary_Payor,
  payor.C_Tertiary_Payor,
  payor.D_Attorney_Payor,
  payor.E_Employer_Payor,
  payor.F_Special_Primary_Payor,
  payor.G_Special_Secondary_Payor,
  payor.H_Capitation_CAP_Payor,
  payor.J_Quaternary_Payor,
  payor.M_Medical_Records_Reques_Payor,
  payor.N_Crossing_Tax_IDs_Payor,
  payor.O_Online_Payments_Payor,
  payor.Other_Payor,
  payor.P_Patient_Payor,
  payor.S_Social_Security_Disab_Payor,
  payor.T_Temporary_Payor,
  payor.U_Unapplied_Payor,
  payor.X_Invalid_Primary_Payor,
  payor.Y_Invalid_Secondary_Payor,                         
  payor.Z_Invalid_Other_Payor
FROM 
  presentation_data p
LEFT JOIN {{ ref('rtp_dm_appointment_type') }} AS t on p.appt_code = t.code
LEFT JOIN treatment_category cat ON cat.DOS = p.DOS AND cat.PAT_NUM = p.Pat_Num AND cat.TICKET_INDEX = p.ticket_index AND cat.CASE_CODE = p.case_code
LEFT JOIN visit_payment_breakdown_by_payor payor ON payor.service_date = p.DOS AND payor.patient_code = p.Pat_Num AND payor.visit_guid = p.ticket_index AND payor.case_number = p.case_code