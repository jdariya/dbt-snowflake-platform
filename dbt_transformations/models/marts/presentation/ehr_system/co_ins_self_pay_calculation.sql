WITH vben_next AS (
    SELECT
        ver.guid,
        lead(ver.verify_date) OVER(
            PARTITION BY ver.patient_code,
            ver.case_number,
            ver.insurance_guid
            ORDER BY
                ver.verify_date,
                ver.id
        ) AS next_start_date
    FROM
        {{ ref('rtp_ft_therapy_benefit_verification')}} ver
),
vben AS (
    SELECT
        v.guid AS visit_guid,
        v.location_code,
        v.patient_code,
        v.case_number,
		CASE
			WHEN bv.copay_type <> 'None' AND pins.bill_code = 'A'				  
			THEN 
				CASE
					WHEN bv.copay_type = 'Visit Count' 
					THEN 
						CASE
							WHEN v.poc_used > bv.visit_count_copay_from_4 THEN bv.visit_count_copay_amount_4
							WHEN v.poc_used > bv.visit_count_copay_from_3 THEN bv.visit_count_copay_amount_3
							WHEN v.poc_used > bv.visit_count_copay_from_2 THEN bv.visit_count_copay_amount_2
							WHEN (v.poc_used <= bv.visit_count_copay_to_1 OR bv.visit_count_copay_to_1 IS NULL) AND v.poc_used >= bv.visit_count_copay_from_1 THEN bv.visit_count_copay_amount_1
							ELSE 0
						END
					ELSE 
						CASE
							WHEN bv.required_payment LIKE '%$%' 
							THEN SUBSTRING(bv.required_payment, 2)::numeric(18, 0)
							ELSE bv.required_payment 
						END 
				END
			ELSE 0
		END AS copay,

        ROW_NUMBER() OVER (
            PARTITION BY v.patient_code,
            v.service_datetime:: date,
            v.guid
            ORDER BY
                CASE
					WHEN v.case_number = bv.case_number THEN 1
					WHEN LEFT(v.case_number, 2) = LEFT(bv.case_number, 2) AND RIGHT(bv.case_number, 3) = 'ZZZ' THEN 2
					WHEN bv.case_number IS NULL OR bv.case_number = 'ZZZZZ' THEN 3
					ELSE 4 
				END
        ) AS rank,
		
        AVG(bv.out_of_pocket_maximum) - 
		
		COALESCE(
            SUM(
                CASE
					WHEN is_deductible_amounts_included = FALSE AND is_copay_transfer = FALSE AND l.insurance_bill_code = 'P' THEN 0
                    ELSE l.debit_amount 
                END
            ), 0) - 
			COALESCE(
            SUM(
                CASE
					WHEN is_deductible_amounts_included = FALSE AND is_copay_transfer = FALSE AND l.insurance_bill_code = 'P' THEN 0
					ELSE l.credit_amount 
				END
		), 0) - 
		
		AVG(
			CASE
				WHEN benefits_refresh_month_day IS NOT NULL
				AND outside_benefits_as_of_date BETWEEN 
				CASE
					WHEN bv.verify_date IS NOT NULL 
					AND bv.verify_date < CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
					THEN DATEADD(year,-1,(CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar),5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date))
					ELSE CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar),5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
				END
				AND DATEADD(day,-1,DATEADD(year,1,
					CASE
						WHEN bv.verify_date IS NOT NULL AND bv.verify_date < CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
						THEN DATEADD(year, -1, CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar),5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date)
						ELSE CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
					END)
				)
				THEN COALESCE(bv.out_of_pocket_maximum_used_outside_ehr_system, 0)
				ELSE 0 
			END
		) -

		AVG(
            CASE
				WHEN is_deductible_amounts_included = TRUE
				AND bv.deductible_refresh_month_day IS NOT NULL
				AND outside_deductible_as_of_date BETWEEN 
                    CASE
                        WHEN bv.verify_date IS NOT NULL	AND bv.verify_date < (CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date) 
                        THEN DATEADD(year, -1, (CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date))
                        ELSE (CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date) 
                    END
				AND 
                    DATEADD(day, -1, DATEADD(year, 1, 
					CASE 
						WHEN bv.verify_date IS NOT NULL AND bv.verify_date <  CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
						THEN DATEADD(year, -1, CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date)
						ELSE CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
					END)) 
				THEN COALESCE(yearly_deductible_used_outside_ehr_system, 0)
				ELSE 0 
			END
        ) AS out_of_pocket_maximum_remaining
    FROM {{ ref('rtp_ft_visit')}} v
    LEFT JOIN {{ ref('rtp_lk_visit_payor')}} vp 
        ON v.guid = vp.visit_guid
    LEFT JOIN {{ ref('rtp_ft_therapy_benefit_verification')}} bv 
        ON v.patient_code = bv.patient_code
        AND bv.verify_date <= v.service_datetime:: date
        AND vp.primary_insurance_guid = bv.insurance_guid
    LEFT JOIN {{ ref('rtp_ft_patient_insurance')}} pins 
        ON vp.primary_insurance_guid = pins.guid
    LEFT JOIN vben_next 
        ON bv.guid = vben_next.guid
    LEFT JOIN {{ ref('rtp_ft_ledger_new')}} l 
        ON l.patient_code = bv.patient_code
        AND l.primary_insurance_guid = bv.insurance_guid
        AND l.insurance_bill_code != 'A'
        AND l.service_date BETWEEN 
            CASE
                WHEN bv.verify_date IS NOT NULL
                AND bv.verify_date < CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
                THEN DATEADD(year, -1, CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date)
                ELSE CONCAT(LEFT(COALESCE(bv.verify_date:: varchar, current_date:: varchar), 5), COALESCE(bv.benefits_refresh_month_day, '01-01')):: date
            END
            AND v.service_datetime:: date
        AND l.entry_code IN ('T')
    LEFT JOIN {{ ref('rtp_ft_ledger_additional')}} additional
        ON l.ledger_item_guid = additional.guid
    WHERE
		v.is_no_visit = False
        AND (vben_next.next_start_date IS NULL OR vben_next.next_start_date > v.service_datetime:: date)
        AND v.is_amended = False
    GROUP BY
        v.guid,
        bv.copay_type,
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
        bv.required_payment,
        v.service_datetime,
        v.patient_code,
        v.case_number,
        bv.case_number,
        pins.bill_code,
        v.location_code
),
ppac AS (
    SELECT
        v.guid AS visit_guid,
        v.location_code,
		v.case_number,
        v.patient_code,
        out_of_pocket_maximum_adjustment_code,
        CASE
			WHEN copay_type IS NOT NULL AND copay_type <> '' AND copay_template_code NOT IN ('DED', 'CODED') THEN 
			CASE
				WHEN copay_type = 'Visit Count' 
				THEN 
					CASE
						WHEN v.poc_used > visit_count_copay_from_4 THEN visit_count_copay_amount_4
						WHEN v.poc_used > visit_count_copay_from_3 THEN visit_count_copay_amount_3
						WHEN v.poc_used > visit_count_copay_from_2 THEN visit_count_copay_amount_2
						ELSE visit_count_copay_amount_1 
					END
				ELSE 
					CASE
						WHEN required_payment LIKE '%$%' THEN "substring"(required_payment, 2):: numeric(18, 0) 
						ELSE required_payment 
					END 
				END
			ELSE NULL:: numeric 
		END
		AS required_coinsurance,
        ROW_NUMBER() OVER (
            PARTITION BY v.patient_code,
            v.service_datetime:: date
            ORDER BY
                CASE
                WHEN v.case_number = ppa.case_number THEN 1
                WHEN "left"(v.case_number, 2) = "left"(ppa.case_number, 2) AND "right"(ppa.case_number, 3) = 'ZZZ' AND ppa.verify_benefits_status_code <> 'VOID' THEN 2
                WHEN "left"(v.case_number, 2) = "left"(ppa.case_number, 2) AND "right"(ppa.case_number, 3) = 'ZZZ' AND ppa.verify_benefits_status_code = 'VOID' THEN 3
                WHEN (ppa.case_number IS NULL OR ppa.case_number = 'ZZZZZ') AND ppa.verify_benefits_status_code <> 'VOID' THEN 4
                WHEN (ppa.case_number IS NULL OR ppa.case_number = 'ZZZZZ') AND ppa.verify_benefits_status_code = 'VOID' THEN 5
                ELSE 6 END
        ) AS rank
    FROM {{ ref('rtp_ft_visit')}} AS v
	LEFT JOIN {{ ref('rtp_ft_patient_payment_agreement')}} AS ppa
		ON v.patient_code = ppa.patient_code
		AND (v.service_datetime:: date >= ppa.effective_from_date
		OR ppa.effective_from_date IS NULL)
		AND (v.service_datetime:: date <= ppa.effective_to_date
		OR ppa.effective_to_date IS NULL)
    WHERE
        v.is_no_visit = False
        AND v.is_amended = False
        AND (
            v.case_number = ppa.case_number
            OR ("left"(v.case_number, 2) = "left"(ppa.case_number, 2) AND "right"(ppa.case_number, 3) = 'ZZZ')
            OR (ppa.case_number IS NULL OR ppa.case_number = 'ZZZZZ')
        )
)
SELECT
	ppac.patient_code,
	ppac.case_number, 
	ppac.location_code,
    SUM(CASE
        WHEN out_of_pocket_maximum_adjustment_code IS NULL OR  ((out_of_pocket_maximum_remaining > 0 OR out_of_pocket_maximum_remaining IS NULL) AND copay > 0) THEN required_coinsurance
		ELSE 0 
	END) AS co_ins_required,
    SUM(CASE
        WHEN out_of_pocket_maximum_adjustment_code = 'SPD' AND  (out_of_pocket_maximum_remaining > 0 OR out_of_pocket_maximum_remaining IS NULL) THEN copay 
		ELSE 0 
	END) AS self_pay_required
FROM ppac 
LEFT JOIN vben
ON vben.visit_guid = ppac.visit_guid
AND vben.rank = 1
AND ppac.rank = 1
GROUP BY ppac.patient_code, ppac.case_number, ppac.location_code