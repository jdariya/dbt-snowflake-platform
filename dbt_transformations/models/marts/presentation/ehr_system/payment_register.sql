SELECT
    lgr.ledger_item_guid AS ledger_item_index,
    MIN(lgr.post_date) AS post_date,
    MAX(lgr.deposit_date) AS dep_date,
    MAX(lgr.general_ledger_date) AS check_date,
    MIN(lgr.add_datetime) AS add_datetime,
    MAX(lgra.payment_bank_reference) AS bank_ref_num,
    MAX(loc.category_code) AS loc_cat,
    MAX(lgra.payment_code) AS code,
    MAX(lgra.user_code) AS user,
    MAX(pmt.name) AS description,
    MAX(lgra.payment_check_number) AS check_num,
    SUM((lgr.debit_amount * 1.00) + lgr.credit_amount) AS payment,
    MAX(lgr.patient_code) AS patient_number,
    MAX(CONCAT(NVL(pat.last_name, ''), ', ', NVL(pat.first_name, ''))) AS patient_name,
    MAX(lgr.entry_code) AS entry,
    MAX(insur.insurance_code) AS insurance_code,
    MAX(ins.name) AS insurance_name,
    MAX(ins.financial_class_code) AS insurance_fc,
    MAX(loca.region) AS region,
    MIN(lgr.location_code) AS primary_location,
    MAX(loc.name) AS location_name,
    MAX(lgr.case_number) AS program,
    MAX(lgr.insurance_bill_code) AS responsibility,
    MAX(lgr.billing_provider_code) AS doctor
FROM
    {{ ref('rtp_ft_ledger_new') }} AS lgr
JOIN
    {{ ref('rtp_ft_ledger_additional') }} AS lgra ON lgra.guid = lgr.ledger_item_guid
LEFT JOIN
    {{ ref('rtp_dm_payment') }} AS pmt ON pmt.code = lgra.payment_code
LEFT JOIN
    {{ ref('rtp_dm_location') }} AS loc ON loc.code = lgr.location_code
LEFT JOIN
    {{ ref('rtp_dm_location_i00255') }} AS loca ON loca.code = loc.code
LEFT JOIN
    {{ ref('rtp_dm_patient') }} AS pat ON pat.code = lgr.patient_code
LEFT JOIN
    {{ ref('rtp_ft_patient_insurance') }} AS insur ON insur.guid = lgr.insurance_guid
LEFT JOIN
    {{ ref('rtp_dm_insurance') }} AS ins ON ins.code = insur.insurance_code
WHERE
    lgr.entry_code = 'P'
    AND lgr.is_payment_posting_virtual_adjustment = FALSE
GROUP BY
    lgr.ledger_item_guid
HAVING
    MIN(lgr.post_date) BETWEEN DATE_TRUNC(YEAR, CURRENT_DATE()) AND DATEADD(DAY, -1, CURRENT_DATE())
ORDER BY
    post_date, ledger_item_index