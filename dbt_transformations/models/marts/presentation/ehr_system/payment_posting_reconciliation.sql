WITH pay_register AS (
SELECT lgr.ledger_item_guid AS "Ledger Item Index", MIN(lgr.post_date) AS "Post Date", MAX(lgr.deposit_date) AS "Dep Date", 
    MAX(lgr.general_ledger_date) AS "Check Date", MIN(lgr.add_datetime) AS "Add Datetime", 
    MAX(lgra.payment_bank_reference) AS "Bank Ref Num", MAX(loc.category_code) AS "Loc Cat", 
    MAX(lgra.payment_code) AS "Code", MAX(lgra.user_code) AS "User", MAX(pmt.name) AS "Desc",
    MAX(lgra.payment_check_number) AS "Check Num", ROUND(SUM((lgr.debit_amount * 1.00) + lgr.credit_amount),2) AS Payment,
    MAX(lgr.patient_code) AS PN, MAX(CONCAT(NVL(pat.last_name,''),', ',NVL(pat.first_name,''))) AS "Patient Name",
    MAX(lgr.entry_code) As "Entry", MAX(insur.insurance_code) AS "Ins", MAX(ins.name) AS "Ins Name", 
    MAX(ins.financial_class_code) AS "Ins FC", MAX(loca.region) AS "Region", MIN(lgr.location_code) AS "P Loc",
    MAX(loc.name) AS "Loc Name", MAX(lgra.deposit_location_code) AS "D Loc", MAX(lgr.case_number) AS "Prog", 
    MAX(lgr.insurance_bill_code) AS "Resp", MAX(lgr.billing_provider_code) AS "Doc", MAX(pat.status_code) AS "Pat Status"
FROM {{ ref('rtp_ft_ledger_new') }} AS lgr
JOIN {{ ref('rtp_ft_ledger_additional') }} AS lgra ON lgra.guid = lgr.ledger_item_guid
LEFT JOIN {{ ref('rtp_dm_payment') }} AS pmt ON pmt.code = lgra.payment_code
LEFT JOIN {{ ref('rtp_dm_location') }} AS loc ON loc.code = lgr.location_code
LEFT JOIN {{ ref('rtp_dm_location_i00255') }} AS loca ON loca.code = loc.code
LEFT JOIN {{ ref('rtp_dm_patient') }} AS pat ON pat.code = lgr.patient_code
LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS insur ON  insur.guid = lgr.insurance_guid 
LEFT JOIN {{ ref('rtp_dm_insurance') }} AS ins ON ins.code = insur.insurance_code
WHERE
    lgr.entry_code = 'P' AND lgr.is_payment_posting_virtual_adjustment = FALSE
GROUP BY lgr.ledger_item_guid
ORDER BY "Add Datetime", lgr.ledger_item_guid
),

payApplication AS (
SELECT p.*, lgr.post_date AS TransactionDate, (lgr.credit_amount + lgr.debit_amount) AS PmtSubAmount,
    lgrC.ledger_item_guid AS ChargeGUID, lgrC.original_date AS ChargePostDate, lgrC.service_date AS ChargeDOS,
    lc.code AS RT_Charge_Code, lc.cpt_code AS CPT, ROUND((lgrC.credit_amount + lgrC.debit_amount) * 1.00,2) AS ChargeBilledAmt,
    lc.expected AS ChargeExpectedAmt, lc.units AS ChargeUnits, lgrC.visit_guid AS ChargeTicketIndex, 
    coalesce(plc.orig_ticket_index,lgrC.visit_guid) AS ORIG_TICKET_INDEX
FROM pay_register AS p
LEFT JOIN {{ ref('rtp_ft_ledger_new') }} AS lgr ON lgr.ledger_item_guid = p."Ledger Item Index"
LEFT JOIN {{ ref('rtp_ft_ledger_new') }} AS lgrC ON lgrC.ledger_item_guid = lgr.apply_to_charge_guid AND lgrC.entry_code = 'C'
LEFT JOIN {{ ref('rtp_ft_ledger_charge') }} AS lc ON lc.guid = lgrC.ledger_item_guid
LEFT JOIN {{ ref('ledger_charge_src') }} AS plc ON plc.charge_index = lgrC.ledger_item_guid
ORDER BY lgr.original_date, lgr.post_date
)

SELECT pa."Ledger Item Index" AS PmtGUID, MAX(pa.PN) AS PatNum, MAX(pa."Pat Status") AS PatStatus, MIN(pa."Post Date") AS PmtPostDate, MAX(pa."Dep Date") AS PmtDepDate, 
    MAX(pa."Code") AS PmtCode, MAX(pa."Check Num") AS PmtCheckNum, MAX(pa."Bank Ref Num") AS PmtBankRefNum, MAX(pa."P Loc") AS PmtLocCode, 
    MAX(pLoc.ehr_system_name) AS PmtLocName, MAX(pa."D Loc") AS PmtDepositLocCode, MAX(dLoc.ehr_system_name) AS DepositlocName, pa.chargeguid AS ChgGUID, 
    MAX(pa.ChargeDOS) AS ChgDOS, MAX(pa.rt_charge_code) AS ChargeCode, MAX(pa.CPT) AS CPT, MAX(pa.ChargeBilledAmt) AS ChgBilled, 
    MAX(ROUND(pa.ChargeExpectedAmt,2)) AS ChgExpected, SUM(ROUND(pa.PmtSubAmount * -1.00,2)) AS PmtSubAmt, pa.TransactionDate AS TransDate, pa.orig_ticket_index, 
    CASE WHEN pa.orig_ticket_index IS NULL THEN PmtSubAmt ELSE 0.00 END AS UnappliedPmtAmt
FROM payapplication AS pa
LEFT JOIN {{ ref('org_location_crosswalk') }} AS pLoc ON pLoc.rt_loc_id = pa."P Loc"
LEFT JOIN {{ ref('org_location_crosswalk') }} AS dLoc ON dLoc.rt_loc_id = pa."D Loc"
GROUP BY pa."Ledger Item Index", pa.chargeguid, pa.TransactionDate, pa.orig_ticket_index
ORDER BY pa."Ledger Item Index", pa.chargeguid, pa.TransactionDate, pa.orig_ticket_index