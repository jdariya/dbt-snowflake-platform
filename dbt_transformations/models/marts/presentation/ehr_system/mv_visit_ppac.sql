WITH ranked_matches AS (
  SELECT 
    v.guid AS visit_guid, 
    ppa.guid AS ppac_guid, 
    out_of_pocket_maximum, 
    out_of_pocket_maximum_adjustment_code, 
    copay_type, 
    copay_template_code, 
    CASE WHEN copay_type IS NOT NULL 
    AND copay_type::text <> ''::text 
    AND copay_template_code::text IN ('DED', 'CODED') THEN CASE WHEN copay_type::text = 'Visit Count'::text THEN CASE WHEN visit_count_copay_from_4 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_4 THEN visit_count_copay_amount_4 WHEN visit_count_copay_from_3 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_3 THEN visit_count_copay_amount_3 WHEN visit_count_copay_from_2 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_2 THEN visit_count_copay_amount_2 WHEN visit_count_copay_from_1 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_1 THEN visit_count_copay_amount_1 ELSE visit_count_copay_amount_1 END ELSE CASE WHEN required_payment::text LIKE '%$%' THEN "substring"(required_payment::text, 2)::numeric(18, 0) ELSE required_payment END END ELSE NULL::numeric END AS required_deductible, 
    CASE WHEN copay_type IS NOT NULL 
    AND copay_type::text <> ''::text 
    AND copay_template_code::text NOT IN ('DED', 'CODED') THEN CASE WHEN copay_type::text = 'Visit Count'::text THEN CASE WHEN visit_count_copay_from_4 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_4 THEN visit_count_copay_amount_4 WHEN visit_count_copay_from_3 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_3 THEN visit_count_copay_amount_3 WHEN visit_count_copay_from_2 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_2 THEN visit_count_copay_amount_2 WHEN visit_count_copay_from_1 IS NOT NULL 
    AND v.poc_used > visit_count_copay_from_1 THEN visit_count_copay_amount_1 ELSE visit_count_copay_amount_1 END ELSE CASE WHEN required_payment::text LIKE '%$%' THEN "substring"(required_payment::text, 2)::numeric(18, 0) ELSE required_payment END END ELSE NULL::numeric END AS required_coinsurance, 
    ROW_NUMBER() OVER (
      PARTITION BY v.patient_code, 
      v.case_number, 
      v.service_datetime::date 
      ORDER BY 
        CASE WHEN v.case_number::text = ppa.case_number::text THEN 1 WHEN "left"(
          v.case_number::text, 
          2
        ) = "left"(
          ppa.case_number :: text, 
          2
        ) 
        AND "right"(
          ppa.case_number::text, 
          3
        ) = 'ZZZ'::text 
        AND ppa.verify_benefits_status_code::text <> 'VOID'::text THEN 2 WHEN "left"(
          v.case_number::text, 
          2
        ) = "left"(
          ppa.case_number::text, 
          2
        ) 
        AND "right"(
          ppa.case_number::text, 
          3
        ) = 'ZZZ'::text 
        AND ppa.verify_benefits_status_code::text = 'VOID'::text THEN 3 WHEN (
          ppa.case_number IS NULL 
          OR ppa.case_number = 'ZZZZZ'
        ) 
        AND ppa.verify_benefits_status_code::text <> 'VOID'::text THEN 4 WHEN (
          ppa.case_number IS NULL 
          OR ppa.case_number = 'ZZZZZ'
        ) 
        AND ppa.verify_benefits_status_code::text = 'VOID'::text THEN 5 ELSE 6 END
    ) AS rank 
  FROM 
    {{ ref('rtp_ft_visit') }} AS v 
    JOIN {{ ref('rtp_ft_patient_payment_agreement') }} AS ppa ON v.patient_code = ppa.patient_code 
    AND (
      v.service_datetime :: date >= ppa.effective_from_date 
      OR ppa.effective_from_date IS NULL
    ) 
    AND (
      v.service_datetime :: date <= ppa.effective_to_date 
      OR ppa.effective_to_date IS NULL
    ) 
  WHERE 
    v.is_no_visit = False 
    AND v.is_amended = False 
    AND (
      v.case_number = ppa.case_number 
      OR (
        "left"(v.case_number, 2) = "left"(
          ppa.case_number, 
          2
        ) 
        AND "right"(
          ppa.case_number, 
          3
        ) = 'ZZZ'
      ) 
      OR (
        ppa.case_number IS NULL 
        OR ppa.case_number = 'ZZZZZ'
      )
    )
) 
SELECT 
  visit_guid, 
  ppac_guid, 
  out_of_pocket_maximum, 
  out_of_pocket_maximum_adjustment_code, 
  copay_type, 
  copay_template_code, 
  required_deductible, 
  required_coinsurance 
FROM 
  ranked_matches 
WHERE 
  rank = 1
