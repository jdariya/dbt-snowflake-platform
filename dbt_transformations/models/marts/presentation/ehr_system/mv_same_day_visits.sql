SELECT 
  patient_code, 
  service_date, 
  visit_count 
FROM 
  (
    SELECT 
      v.patient_code, 
      v.service_datetime::date AS service_date, 
      count(DISTINCT v.guid) AS visit_count 
    FROM 
      {{ ref('rtp_ft_visit') }} AS v 
    WHERE 
      v.is_no_visit = FALSE 
      AND v.is_amended = FALSE 
    GROUP BY 
      v.patient_code, 
      v.service_datetime::date
  )
