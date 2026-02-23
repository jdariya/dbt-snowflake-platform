WITH vben_next AS (
  SELECT 
    tbv.guid, 
    lead(
      tbv.verify_date
    ) OVER(
      PARTITION BY tbv.patient_code, 
      tbv.case_number, 
      tbv.insurance_guid 
      ORDER BY 
        tbv.verify_date, 
        tbv.id
    ) AS next_start_date 
  FROM 
    {{ ref('rtp_ft_therapy_benefit_verification') }} AS tbv
), 
ranked_matches AS (
  SELECT 
    v.guid AS visit_guid, 
    bv.guid AS vben_guid, 
    bv.standard_copay_type_code as standard_copay_type_code, 
    CASE WHEN bv.copay_type <> 'None' 
    AND primaryins.financial_class_code::text <> 'SP'::text 
    AND pins.bill_code = 'A' THEN CASE WHEN bv.copay_type = 'Visit Count' THEN CASE WHEN bv.visit_count_copay_from_4 IS NOT NULL 
    AND v.poc_used > bv.visit_count_copay_from_4 THEN bv.visit_count_copay_amount_4 WHEN bv.visit_count_copay_from_3 IS NOT NULL 
    AND v.poc_used > bv.visit_count_copay_from_3 THEN bv.visit_count_copay_amount_3 WHEN bv.visit_count_copay_from_2 IS NOT NULL 
    AND v.poc_used > bv.visit_count_copay_from_2 THEN bv.visit_count_copay_amount_2 WHEN (
      v.poc_used <= bv.visit_count_copay_to_1 
      OR bv.visit_count_copay_to_1 IS NULL
    ) 
    AND v.poc_used >= bv.visit_count_copay_from_1 
    AND bv.visit_count_copay_from_1 IS NOT NULL THEN bv.visit_count_copay_amount_1 ELSE 0::numeric END ELSE CASE WHEN bv.required_payment LIKE '%$%' THEN "substring"(bv.required_payment, 2)::numeric(18, 0) ELSE bv.required_payment END END ELSE 0::numeric END AS copay, 
    ROW_NUMBER() OVER (
      PARTITION BY v.patient_code, 
      v.service_datetime::date, 
      v.guid 
      ORDER BY 
        CASE WHEN v.case_number = bv.case_number THEN 1 WHEN LEFT(v.case_number, 2) = LEFT(bv.case_number, 2) 
        AND RIGHT(bv.case_number, 3) = 'ZZZ' THEN 2 WHEN bv.case_number IS NULL 
        or bv.case_number = 'ZZZZZ' THEN 3 ELSE 4 END
    ) AS rank, 
    avg(bv.out_of_pocket_maximum) - COALESCE(
      SUM(
        CASE WHEN is_deductible_amounts_included = FALSE 
        AND is_copay_transfer = FALSE 
        AND l.insurance_bill_code = 'P' THEN 0 ELSE l.debit_amount END
      ), 
      0
    ) - COALESCE(
      SUM(
        CASE WHEN is_deductible_amounts_included = FALSE 
        AND is_copay_transfer = FALSE 
        AND l.insurance_bill_code = 'P' THEN 0 ELSE l.credit_amount END
      ), 
      0
    ) - AVG(
      CASE WHEN outside_benefits_as_of_date BETWEEN CASE WHEN bv.verify_date IS NOT NULL 
      AND bv.verify_date < (
        CONCAT(
          LEFT(
            COALESCE(
              bv.verify_date::varchar, current_date::varchar
            ), 
            5
          ), 
          COALESCE(
            bv.benefits_refresh_month_day, '01-01'
          )
        )::date
      ) THEN DATEADD(
        year, 
        -1, 
        (
          CONCAT(
            LEFT(
              COALESCE(
                bv.verify_date::varchar, current_date::varchar
              ), 
              5
            ), 
            COALESCE(
              bv.benefits_refresh_month_day, '01-01'
            )
          ):: date
        )
      ) ELSE (
        CONCAT(
          LEFT(
            COALESCE(
              bv.verify_date :: varchar, current_date :: varchar
            ), 
            5
          ), 
          COALESCE(
            bv.benefits_refresh_month_day, '01-01'
          )
        ):: date
      ) END 
      AND DATEADD(
        day, 
        -1, 
        DATEADD(
          year, 
          1, 
          CASE WHEN bv.verify_date IS NOT NULL 
          AND bv.verify_date < (
            CONCAT(
              LEFT(
                COALESCE(
                  bv.verify_date :: varchar, current_date :: varchar
                ), 
                5
              ), 
              COALESCE(
                bv.benefits_refresh_month_day, '01-01'
              )
            ):: date
          ) THEN DATEADD(
            year, 
            -1, 
            (
              CONCAT(
                LEFT(
                  COALESCE(
                    bv.verify_date :: varchar, current_date :: varchar
                  ), 
                  5
                ), 
                COALESCE(
                  bv.benefits_refresh_month_day, '01-01'
                )
              ):: date
            )
          ) ELSE (
            CONCAT(
              LEFT(
                COALESCE(
                  bv.verify_date :: varchar, current_date :: varchar
                ), 
                5
              ), 
              COALESCE(
                bv.benefits_refresh_month_day, '01-01'
              )
            ):: date
          ) END
        )
      ) 
      AND benefits_refresh_month_day IS NOT NULL THEN COALESCE(
        bv.out_of_pocket_maximum_used_outside_ehr_system, 
        0
      ) ELSE 0 END
    ) - AVG(
      CASE WHEN is_deductible_amounts_included = TRUE 
      AND bv.deductible_refresh_month_day IS NOT NULL 
      AND outside_deductible_as_of_date BETWEEN CASE WHEN bv.verify_date IS NOT NULL 
      AND bv.verify_date < (
        CONCAT(
          LEFT(
            COALESCE(
              bv.verify_date :: varchar, current_date :: varchar
            ), 
            5
          ), 
          COALESCE(
            bv.benefits_refresh_month_day, '01-01'
          )
        ):: date
      ) THEN DATEADD(
        year, 
        -1, 
        (
          CONCAT(
            LEFT(
              COALESCE(
                bv.verify_date :: varchar, current_date :: varchar
              ), 
              5
            ), 
            COALESCE(
              bv.benefits_refresh_month_day, '01-01'
            )
          ):: date
        )
      ) ELSE (
        CONCAT(
          LEFT(
            COALESCE(
              bv.verify_date :: varchar, current_date :: varchar
            ), 
            5
          ), 
          COALESCE(
            bv.benefits_refresh_month_day, '01-01'
          )
        ):: date
      ) END 
      AND DATEADD(
        day, 
        -1, 
        DATEADD(
          year, 
          1, 
          CASE WHEN bv.verify_date IS NOT NULL 
          AND bv.verify_date < (
            CONCAT(
              LEFT(
                COALESCE(
                  bv.verify_date :: varchar, current_date :: varchar
                ), 
                5
              ), 
              COALESCE(
                bv.benefits_refresh_month_day, '01-01'
              )
            ):: date
          ) THEN DATEADD(
            year, 
            -1, 
            (
              CONCAT(
                LEFT(
                  COALESCE(
                    bv.verify_date :: varchar, current_date :: varchar
                  ), 
                  5
                ), 
                COALESCE(
                  bv.benefits_refresh_month_day, '01-01'
                )
              ):: date
            )
          ) ELSE (
            CONCAT(
              LEFT(
                COALESCE(
                  bv.verify_date :: varchar, current_date :: varchar
                ), 
                5
              ), 
              COALESCE(
                bv.benefits_refresh_month_day, '01-01'
              )
            ):: date
          ) END
        )
      ) THEN COALESCE(
        yearly_deductible_used_outside_ehr_system, 
        0
      ) ELSE 0 END
    ) as out_of_pocket_maximum_remaining, 
    bv.copay_type 
  FROM 
    {{ ref('rtp_ft_visit') }} AS v 
    JOIN {{ ref('rtp_lk_visit_payor') }} AS vp ON v.guid::text = vp.visit_guid::text 
    LEFT JOIN {{ ref('rtp_ft_therapy_benefit_verification') }} AS bv ON v.patient_code = bv.patient_code 
        AND bv.verify_date <= v.service_datetime::date 
        AND vp.primary_insurance_guid :: text = bv.insurance_guid::text 
    JOIN {{ ref('rtp_ft_patient_insurance') }} AS pins ON vp.primary_insurance_guid::text = pins.guid::text 
    JOIN {{ ref('rtp_dm_insurance') }} AS primaryins ON pins.insurance_code::text = primaryins.code::text 
    LEFT JOIN vben_next ON bv.guid :: text = vben_next.guid :: text 
    LEFT JOIN {{ ref('rtp_ft_ledger_new') }} AS l ON l.patient_code = bv.patient_code 
    AND l.primary_insurance_guid = bv.insurance_guid 
    AND l.insurance_bill_code != 'A' 
    AND l.service_date BETWEEN CASE WHEN bv.verify_date IS NOT NULL 
    AND bv.verify_date < (
      CONCAT(
        LEFT(
          COALESCE(
            bv.verify_date :: varchar, current_date :: varchar
          ), 
          5
        ), 
        COALESCE(
          bv.benefits_refresh_month_day, '01-01'
        )
      ):: date
    ) THEN DATEADD(
      year, 
      -1, 
      (
        CONCAT(
          LEFT(
            COALESCE(
              bv.verify_date :: varchar, current_date :: varchar
            ), 
            5
          ), 
          COALESCE(
            bv.benefits_refresh_month_day, '01-01'
          )
        )::date
      )
    ) ELSE (
      CONCAT(
        LEFT(
          COALESCE(
            bv.verify_date::varchar, current_date::varchar
          ), 
          5
        ), 
        COALESCE(
          bv.benefits_refresh_month_day, '01-01'
        )
      )::date
    ) END 
    AND v.service_datetime::date 
    AND l.entry_code IN ('T') 
    LEFT JOIN {{ ref('rtp_ft_ledger_additional') }} AS la ON l.ledger_item_guid = la.guid 
  WHERE 
    (
      vben_next.next_start_date IS NULL 
      OR vben_next.next_start_date > v.service_datetime::date
    ) 
    AND v.is_no_visit = False 
    AND v.is_amended = False 
  GROUP BY 
    v.guid, 
    vben_guid, 
    bv.copay_type, 
    bv.standard_copay_type_code, 
    bv.visit_count_copay_from_4, 
    bv.visit_count_copay_from_3, 
    bv.visit_count_copay_from_2, 
    bv.visit_count_copay_from_1, 
    v.poc_used, 
    bv.visit_count_copay_amount_4, 
    bv.visit_count_copay_amount_3, 
    bv.visit_count_copay_amount_2, 
    bv.visit_count_copay_amount_1, 
    bv.visit_count_copay_to_1, 
    bv.visit_count_copay_to_2, 
    bv.visit_count_copay_to_3, 
    bv.visit_count_copay_to_4, 
    bv.required_payment, 
    v.service_datetime, 
    v.patient_code, 
    v.case_number, 
    bv.case_number, 
    primaryins.financial_class_code, 
    pins.bill_code
) 
SELECT 
  visit_guid, 
  vben_guid, 
  CASE WHEN out_of_pocket_maximum_remaining > 0 
  OR out_of_pocket_maximum_remaining IS NULL THEN copay ELSE 0 END AS copay, 
  out_of_pocket_maximum_remaining, 
  copay_type, 
  standard_copay_type_code 
FROM 
  ranked_matches 
WHERE 
  rank = 1 
  AND copay > 0
