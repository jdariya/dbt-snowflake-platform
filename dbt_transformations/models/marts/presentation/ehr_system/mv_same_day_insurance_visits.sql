SELECT 
  patient_code, 
  primary_insurance_guid, 
  service_date, 
  visit_count 
FROM 
  (
    SELECT 
      v.patient_code,
      vp.primary_insurance_guid,
      v.service_datetime::date AS service_date,
      count(DISTINCT v.guid) AS visit_count
    FROM 
      {{ ref('rtp_ft_visit') }} AS v
      JOIN {{ ref('rtp_lk_visit_payor') }} AS vp ON vp.visit_guid = v.guid 
    WHERE 
      v.is_no_visit = FALSE 
      AND v.is_amended = FALSE
    GROUP BY 
      v.patient_code,
      v.service_datetime::date,
      vp.primary_insurance_guid
  )
