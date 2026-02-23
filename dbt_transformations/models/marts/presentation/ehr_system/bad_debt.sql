WITH bdAdjGroups AS (
    SELECT 
        bdgrp.adjustment_code AS adj_code, 
        adj.name AS adjustment_name, 
        bdgrp.name AS adjustment_category, 
        cust.description_1 AS bd_description
    FROM 
        {{ ref('rtp_dm_adjustment') }} AS adj
    LEFT JOIN 
        {{ ref('rtp_dm_adjustment_bad_debt_grouping_i00255') }} AS bdgrp ON adj.code = bdgrp.adjustment_code
    LEFT JOIN 
        {{ ref('rtp_dm_custom_table_value') }} AS cust ON cust.custom_table_code = 'DEBT' AND bdgrp.adjustment_code = cust.code
)
SELECT 
    lgr.ledger_item_guid AS ledger_item_index,
    MIN(lgr.post_date) AS post_date,
    MAX(loc.category_code) AS loc_category,
    MAX(bdAdj.adjustment_name) AS description,
    ROUND(SUM((lgr.debit_amount * 1.00) + lgr.credit_amount), 2) AS adj_amount,
    MAX(loca.region) AS loc_region,
    MIN(lgr.location_code) AS primary_location,
    MAX(loc.name) AS location_name,
    MIN(lgr.add_datetime) AS add_datetime,
    MAX(bdAdj.adjustment_category) AS category,
    MAX(DATE_TRUNC(MONTH, lgr.service_date)) AS dos_month,
    MAX(lgra.adjustment_code) AS adj_code,
    MAX(lgra.user_code) AS user,
    MAX(lgr.patient_code) AS patient_number,
    MAX(CONCAT(NVL(pat.last_name, ''), ', ', NVL(pat.first_name, ''))) AS patient_name,
    MAX(lgr.entry_code) AS entry,
    MAX(insur.insurance_code) AS insurance_code,
    MAX(ins.name) AS insurance_name,
    MAX(ins.financial_class_code) AS insurance_fc,
    MAX(loca.region) AS region,
    MAX(lgr.case_number) AS program,
    MAX(lgr.insurance_bill_code) AS responsibility,
    MAX(lgr.billing_provider_code) AS doctor
FROM 
    {{ ref('rtp_ft_ledger_new') }} AS lgr
JOIN 
    {{ ref('rtp_ft_ledger_additional') }} AS lgra ON lgra.guid = lgr.ledger_item_guid
JOIN 
    bdAdjGroups AS bdAdj ON bdAdj.adj_code = lgra.adjustment_code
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
    lgr.entry_code = 'A' 
    AND lgr.is_payment_posting_virtual_adjustment = FALSE
GROUP BY 
    lgr.ledger_item_guid
HAVING 
    MIN(lgr.post_date) BETWEEN DATE_TRUNC(YEAR, CURRENT_DATE()) AND DATEADD(DAY, -1, CURRENT_DATE())
ORDER BY 
    post_date, ledger_item_index
