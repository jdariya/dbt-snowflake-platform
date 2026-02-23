SELECT 
  v.guid AS visit_guid, 
  c.guid AS case_guid, 
  v.patient_code AS patient_code, 
  v.case_number AS case_number, 
  vben.copay_type AS copaytype, 
  vben.standard_copay_type_code, 
  vis_ppac.copay_type AS coinstype, 
  vis_ppac.copay_template_code AS ppactemplate, 
  v.location_code AS location_code, 
  v.treating_provider_code AS provider_code, 
  v.service_datetime :: date AS service_date, 
  v.posting_date AS posting_date, 
  v.poc_used AS poc_used, 
  sdv.visit_count AS sameDayVisits, 
  sdiv.visit_count AS sameDayInsVisits, 
  ins.financial_class_code AS visitFC, 
  vp.primary_insurance_guid AS visitInsGuid, 
  v.copay AS visitCopay, 
  case when vben.standard_copay_type_code = 'D' 
  and sdiv.visit_count > 0 then vben.copay / sdiv.visit_count else vben.copay end AS primarycopay, 
  vis_ppac.out_of_pocket_maximum AS patMaxOutPocket, 
  vis_ppac.out_of_pocket_maximum_adjustment_code AS patmaxoutpocketadj, 
  vis_ppac.required_coinsurance AS coInsRequired, 
  vis_ppac.required_deductible AS deductibleRequired, 
  SUM(
    CASE WHEN ln.entry_code = 'P' THEN ln.credit_amount + ln.debit_amount ELSE 0 END
  ) * -1 / sdv.visit_count AS PatientPaymentOnDate, 
  SUM(
    CASE WHEN vben.copay > 0 THEN CASE WHEN ln.entry_code = 'P' 
    AND la.payment_code IN (
      'COCH', 'COCC', 'COCA', 'COACH', 'COCCR', 
      'KOSCC', 'KOSAC', 'TELCC', 'WEBCC'
    ) THEN ln.credit_amount + ln.debit_amount ELSE 0 END ELSE CASE WHEN ln.entry_code = 'P' 
    AND la.payment_code IN (
      'COCH', 'COCC', 'COCA', 'COACH', 'COCCR'
    ) THEN ln.credit_amount + ln.debit_amount ELSE 0 END END
  ) * -1 / sdv.visit_count AS copaypaymentondate, 
  SUM(
    CASE WHEN vis_ppac.required_coinsurance > 0 
    AND vis_ppac.out_of_pocket_maximum_adjustment_code IS NULL THEN CASE WHEN ln.entry_code = 'P' 
    AND (
      la.payment_code IN (
        'KOSCC', 'KOSAC', 'TELCC', 'WEBCC'
      ) 
      OR la.payment_code LIKE 'CI%' 
      OR la.payment_code LIKE 'UP%' 
      OR la.payment_code = 'AUTOP'
    ) THEN ln.credit_amount + ln.debit_amount ELSE 0 END ELSE CASE WHEN ln.entry_code = 'P' 
    AND la.payment_code LIKE 'CI%' THEN ln.credit_amount + ln.debit_amount ELSE 0 END END
  ) * -1 / sdv.visit_count AS coInsPaymentOnDate, 
  SUM(
    CASE WHEN ln.entry_code = 'P' 
    AND (
      la.payment_code LIKE 'UP%' 
      OR la.payment_code = 'AUTOP' 
      OR la.payment_code IN (
        'KOSCC', 'KOSAC', 'TELCC', 'WEBCC'
      )
    ) THEN credit_amount + debit_amount ELSE 0 END
  ) * -1 / sdv.visit_count AS uppaymentondate, 
  SUM(
    CASE WHEN ln.entry_code = 'A' 
    AND la.payment_code = 'FINHD' THEN credit_amount + debit_amount ELSE 0 END
  ) * -1 / sdv.visit_count AS finhdAdjustments, 
  SUM(
    CASE WHEN ln.entry_code = 'A' 
    AND la.payment_code = 'SPD' THEN credit_amount + debit_amount ELSE 0 END
  ) * -1 / sdv.visit_count AS spdAdjustments, 
  SUM(
    CASE WHEN ln.entry_code IN ('C', 'T') THEN credit_amount + debit_amount ELSE 0 END
  ) / sdv.visit_count AS patientChargesBilled, 
  CASE WHEN out_of_pocket_maximum_remaining <= 0 THEN 0 ELSE voided_coinsurance END AS voidedCoinsurance, 
  voided_Deductible AS voidedDeductible, 
  appt.icon_csv AS appointmentpaidicon 
FROM 
  {{ ref('rtp_ft_visit') }} AS v 
  LEFT JOIN {{ ref('mv_visit_vben') }} AS vben ON v.guid = vben.visit_guid 
  JOIN {{ ref('rtp_ft_case') }} AS c ON v.patient_code = c.patient_code 
  AND v.case_number = c.number 
  JOIN {{ ref('rtp_lk_visit_payor') }} AS vp ON v.guid = vp.visit_guid 
  JOIN {{ ref('rtp_ft_patient_insurance') }} AS pi ON vp.primary_insurance_guid = pi.guid 
  JOIN {{ ref('rtp_dm_insurance') }} AS ins ON pi.insurance_code = ins.code 
  JOIN {{ ref('rtp_lk_appointment_visit') }} AS av ON v.guid = av.visit_guid 
  JOIN {{ ref('rtp_ft_appointment') }} AS appt ON av.appointment_guid = appt.guid 
  AND appt.is_history_record = False 
  LEFT JOIN {{ ref('rtp_ft_ledger_new') }} AS ln ON v.patient_code = ln.patient_code 
  AND v.service_datetime :: date = ln.post_date 
  AND ln.insurance_bill_code = 'P' 
  LEFT JOIN {{ ref('rtp_ft_ledger_additional') }} AS la ON ln.ledger_item_guid = la.guid 
  LEFT JOIN {{ ref('mv_same_day_visits') }} AS sdv ON sdv.patient_code = v.patient_code 
  AND sdv.service_date = v.service_datetime :: date 
  LEFT JOIN {{ ref('mv_same_day_insurance_visits') }} AS sdiv ON sdiv.patient_code = v.patient_code 
  AND sdiv.service_date = v.service_datetime :: date 
  AND sdiv.primary_insurance_guid = vp.primary_insurance_guid 
  LEFT JOIN {{ ref('mv_visit_ppac') }} AS vis_ppac ON v.guid = vis_ppac.visit_guid 
  LEFT JOIN {{ ref('mv_visit_ppac_voided') }} AS vis_ppac_void ON v.guid = vis_ppac_void.visit_guid 
WHERE 
  appt.status_code IN ('I', 'O') 
GROUP BY 
  v.guid, 
  vben.visit_guid, 
  c.guid, 
  v.patient_code, 
  v.case_number, 
  vben.copay_type, 
  vben.standard_copay_type_code, 
  vis_ppac.copay_type, 
  vis_ppac.copay_template_code, 
  v.location_code, 
  v.treating_provider_code, 
  v.service_datetime :: date, 
  v.posting_date, 
  v.poc_used, 
  sdv.visit_count, 
  sdiv.visit_count, 
  ins.financial_class_code, 
  vp.primary_insurance_guid, 
  v.copay, 
  vben.copay, 
  vis_ppac.out_of_pocket_maximum, 
  vis_ppac.out_of_pocket_maximum_adjustment_code, 
  vis_ppac.required_coinsurance, 
  vis_ppac.required_deductible, 
  appt.icon_csv, 
  vben.out_of_pocket_maximum_remaining, 
  vis_ppac_void.voided_coinsurance, 
  vis_ppac_void.voided_deductible
