{{ config(alias='aba_utilization') }}
WITH
excludeAuthCats AS (
    SELECT DISTINCT TRIM(value, '"') AS SubCat
    FROM {{ref('rtp_dm_custom_table_value')}} AS cust, LATERAL FLATTEN(input => SPLIT(
            CONCAT_WS('', NVL(cust.description_2,''), NVL(cust.description_3, ''), NVL(cust.description_4, '')), ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'ABAAE'
),
custABAUtilCPTs AS (
SELECT 
    abaUtilCPTs.*,
    abaUtilCPTs.PrimaryHours /
    COALESCE(
        NULLIF(
            CASE 
                WHEN UPPER(abaUtilCPTs.PrimaryHrsType) = 'WEEK'  THEN 5
                WHEN UPPER(abaUtilCPTs.PrimaryHrsType) = 'MONTH' THEN 21.75
                ELSE abaUtilCPTs.AuthBusDays
            END,
        0),
        1
    ) AS PerBusDayCPTHours
FROM (
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 1 AS RowNum,
    util.cpt_1_code AS CPT, util.from_1_date AS FromDate, util.to_1_date AS ToDate,
    util.primary_hours_1 AS PrimaryHours, util.primary_hours_frequency_type_1 AS PrimaryHrsType,
    util.units_1 AS Units, util.units_frequency_type_1 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_1_date AND util.to_1_date AND dt.isweekend = 0
    ) AS CustCPTBusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_1_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 2 AS RowNum,
    util.cpt_2_code AS CPT, util.from_2_date AS FromDate, util.to_2_date AS ToDate,
    util.primary_hours_2 AS primaryHours, util.primary_hours_frequency_type_2 AS PrimaryHrsType,
    util.units_2 AS Units, util.units_frequency_type_2 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_2_date AND util.to_2_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_2_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 3 AS RowNum,
    util.cpt_3_code AS CPT, util.from_3_date AS FromDate, util.to_3_date AS ToDate,
    util.primary_hours_3 AS PrimaryHours, util.primary_hours_frequency_type_3 AS PrimaryHrsType,
    util.units_3 AS Units, util.units_frequency_type_3 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_3_date AND util.to_3_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_3_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 4 AS RowNum,
    util.cpt_4_code AS CPT, util.from_4_date AS FromDate, util.to_4_date AS ToDate,
    util.primary_hours_4 AS PrimaryHours, util.primary_hours_frequency_type_4 AS PrimaryHrsType,
    util.units_4 AS Units, util.units_frequency_type_4 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_4_date AND util.to_4_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_4_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 5 AS RowNum,
    util.cpt_5_code AS CPT, util.from_5_date AS FromDate, util.to_5_date AS ToDate,
    util.primary_hours_5 AS PrimaryHours, util.primary_hours_frequency_type_5 AS PrimaryHrsType,
    util.units_5 AS Units, util.units_frequency_type_5 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_5_date AND util.to_5_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_5_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 6 AS RowNum,
    util.cpt_6_code AS CPT, util.from_6_date AS FromDate, util.to_6_date AS ToDate,
    util.primary_hours_6 AS PrimaryHours, util.primary_hours_frequency_type_6 AS PrimaryHrsType,
    util.units_6 AS Units, util.units_frequency_type_6 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_6_date AND util.to_6_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_6_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 7 AS RowNum,
    util.cpt_7_code AS CPT, util.from_7_date AS FromDate, util.to_7_date AS ToDate,
    util.primary_hours_7 AS PrimaryHours, util.primary_hours_frequency_type_7 AS PrimaryHrsType,
    util.units_7 AS Units, util.units_frequency_type_7 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_7_date AND util.to_7_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_7_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 8 AS RowNum,
    util.cpt_8_code AS CPT, util.from_8_date AS FromDate, util.to_8_date AS ToDate,
    util.primary_hours_8 AS PrimaryHours, util.primary_hours_frequency_type_8 AS PrimaryHrsType,
    util.units_8 AS Units, util.units_frequency_type_8 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_8_date AND util.to_8_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_8_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 9 AS RowNum,
    util.cpt_9_code AS CPT, util.from_9_date AS FromDate, util.to_9_date AS ToDate,
    util.primary_hours_9 AS PrimaryHours, util.primary_hours_frequency_type_9 AS PrimaryHrsType,
    util.units_9 AS Units, util.units_frequency_type_9 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_9_date AND util.to_9_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_9_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 10 AS RowNum,
    util.cpt_10_code AS CPT, util.from_10_date AS FromDate, util.to_10_date AS ToDate,
    util.primary_hours_10 AS PrimaryHours, util.primary_hours_frequency_type_10 AS PrimaryHrsType,
    util.units_10 AS Units, util.units_frequency_type_10 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_10_date AND util.to_10_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_10_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 11 AS RowNum,
    util.cpt_11_code AS CPT, util.from_11_date AS FromDate, util.to_11_date AS ToDate,
    util.primary_hours_11 AS PrimaryHours, util.primary_hours_frequency_type_11 AS PrimaryHrsType,
    util.units_11 AS Units, util.units_frequency_type_11 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_11_date AND util.to_11_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_11_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 12 AS RowNum,
    util.cpt_12_code AS CPT, util.from_12_date AS FromDate, util.to_12_date AS ToDate,
    util.primary_hours_12 AS PrimaryHours, util.primary_hours_frequency_type_12 AS PrimaryHrsType,
    util.units_12 AS Units, util.units_frequency_type_12 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_12_date AND util.to_12_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_12_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 13 AS RowNum,
    util.cpt_13_code AS CPT, util.from_13_date AS FromDate, util.to_13_date AS ToDate,
    util.primary_hours_13 AS PrimaryHours, util.primary_hours_frequency_type_13 AS PrimaryHrsType,
    util.units_13 AS Units, util.units_frequency_type_13 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_13_date AND util.to_13_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_13_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 14 AS RowNum,
    util.cpt_14_code AS CPT, util.from_14_date AS FromDate, util.to_14_date AS ToDate,
    util.primary_hours_14 AS PrimaryHours, util.primary_hours_frequency_type_14 AS PrimaryHrsType,
    util.units_14 AS Units, util.units_frequency_type_14 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_14_date AND util.to_14_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_14_code IS NOT NULL
UNION ALL
SELECT orig.patient_code AS PatNum, orig.start_date AS AuthStart, orig.end_date AS AuthEnd,
    orig.case_number AS AuthCaseNum, orig.guid AS AuthGUID, emr.guid AS UtilGUID, 15 AS RowNum,
    util.cpt_15_code AS CPT, util.from_15_date AS FromDate, util.to_15_date AS ToDate,
    util.primary_hours_15 AS PrimaryHours, util.primary_hours_frequency_type_15 AS PrimaryHrsType,
    util.units_15 AS Units, util.units_frequency_type_15 AS UnitFreqType,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN util.from_15_date AND util.to_15_date AND dt.isweekend = 0
    ) AS BusDays,
    (SELECT COUNT(DISTINCT dt.date_at)
        FROM {{ ref('dm_date') }} AS dt
        WHERE dt.date_at BETWEEN orig.start_date AND orig.end_date AND dt.isweekend = 0
    ) AS AuthBusDays
FROM {{ref('rtp_ft_aba_utilization_i00255')}} AS util
JOIN {{ref('rtp_ft_emr_i00255')}} AS emr ON emr.guid = util.guid
JOIN {{ref('rtp_ft_authorization')}} AS orig ON orig.guid = emr.originator_guid
WHERE util.cpt_15_code IS NOT NULL
) AS abaUtilCPTs
--WHERE abaUtilCPTs.AuthGUID = '2BZJYY0HY0Q' -- Example of all lines used in non-patient account (CEB 1/16/2025)
ORDER BY abaUtilCPTs.PatNum, abaUtilCPTs.AuthCaseNum, abaUtilCPTs.AuthGUID, abaUtilCPTs.RowNum
),
AuthCPTs AS (
SELECT auth.patient_code, auth.guid AS AuthGUID, auth.number AS AuthNumber, auth.case_number, insur.bill_code,
    auth.insurance_guid, auth.status, auth.sub_status_code, auth.active_start_date AS AuthActiveStart,
    auth.start_date AS AuthStart, auth.end_date AS AuthEnd, authd.cpt_range_start_code AS CPT, authd.row_number AS AuthRow,
    authd.value AS AuthCPTTotalUnitsAllowed, custScreen.RowNum AS CustScreenRow, custScreen.FromDate,
    custScreen.ToDate, custScreen.PrimaryHours AS CustScreenCPTHours, custScreen.PrimaryHrsType AS HoursType,
    custScreen.CustCPTBusDays AS CPTBusDays, custScreen.AuthBusDays AS AuthBusDays,
    custScreen.PerBusDayCPTHours AS PerBusDayCPTHours
FROM {{ref('rtp_ft_authorization')}} AS auth
LEFT JOIN {{ref('rtp_ft_patient_insurance')}} AS insur On insur.guid = auth.insurance_guid
JOIN {{ref('rtp_ft_authorization_detail')}} AS authd ON authd.guid = auth.guid
JOIN custABAUtilCPTs AS custScreen ON custScreen.AuthGUID = authd.guid
    AND custScreen.CPT = authd.cpt_range_start_code
    AND custScreen.FromDate >= auth.start_date
    AND custScreen.ToDate <= NVL(auth.end_date,CURRENT_DATE())
LEFT JOIN excludeAuthCats AS excl ON excl.SubCat = auth.sub_status_code
WHERE UPPER(auth.case_number) LIKE 'AB%'
    AND NVL(authd.is_exempt,FALSE) = FALSE
    AND auth.start_date >= DATEADD(YEAR,-2,DATE_TRUNC(YEAR,CURRENT_DATE())) --'2024-01-01'
    AND excl.SubCat IS NULL -- Exclude auths with the sub-status of "Authorization Record Invalid" (CEB 2/13/2025)
    --AND auth.guid = '2BZJYY0HY0Q'
ORDER BY auth.patient_code, auth.case_number, auth.start_date, authd.row_number, custScreen.FromDate, custScreen.RowNum
),
visitData AS (
WITH main AS (
    SELECT
        aei.patient_number,
        aei.case_code,
        aei.case_index,
        aei.appointment_datetime AS DOS_Datetime,
        aei.appointment_guid,
        aei.appointment_status,
        aei.appointment_type,
        aei.cancel,
        aei.no_show,
        aei.billing_provider_code,
        aei.billing_provider_category_code,
        aei.rendering_provider_code,
        aei.rendering_provider_category_code,
        aei.note_type,
        aei.note_minutes,
        NVL(aei.units_97151, aei.units_by_abaappt_97151) AS "97151",
        NVL(aei.units_97153, aei.units_by_abaappt_97153) AS "97153",
        NVL(aei.units_97155, aei.units_by_abaappt_97155) AS "97155",
        NVL(aei.units_97156, aei.units_by_abaappt_97156) AS "97156",
        aei.units_abasp AS "abasp",  -- Lowercase
        aei.units_nobil AS "nobil"   -- Lowercase
    FROM {{ ref('aba_ei_excellence_product') }} AS aei
    WHERE
        aei.appointment_date >= DATEADD(YEAR,-1,DATE_TRUNC(YEAR,CURRENT_DATE()))
        AND aei.history_record = FALSE
        AND aei.is_aba_related = TRUE
        AND (NVL(aei.cancel,0) + NVL(aei.no_show,0)) = 0
)
 
-- 97151
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    '97151' AS UnitType,
    "97151" AS Units
FROM main
WHERE NVL("97151", 0) > 0
 
UNION ALL
 
-- 97153
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    '97153' AS UnitType,
    "97153" AS Units
FROM main
WHERE NVL("97153", 0) > 0
 
UNION ALL
 
-- 97155
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    '97155' AS UnitType,
    "97155" AS Units
FROM main
WHERE NVL("97155", 0) > 0
 
UNION ALL
 
-- 97156
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    '97156' AS UnitType,
    "97156" AS Units
FROM main
WHERE NVL("97156", 0) > 0
 
UNION ALL
 
-- ABASP (lowercase)
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    'abasp' AS UnitType,
    "abasp" AS Units
FROM main
WHERE NVL("abasp", 0) > 0
 
UNION ALL
 
-- NOBIL (lowercase)
SELECT
    patient_number, case_code, case_index, DOS_Datetime, appointment_guid,
    appointment_status, appointment_type, cancel, no_show,
    billing_provider_code, billing_provider_category_code,
    rendering_provider_code, rendering_provider_category_code,
    note_type, note_minutes,
    'nobil' AS UnitType,
    "nobil" AS Units
FROM main
WHERE NVL("nobil", 0) > 0
),
 
 
authUtilRaw AS (
SELECT ac.patient_code, ac.authguid, ac.AuthNumber, ac.case_number, ac.insurance_guid, insur.bill_code,
    UPPER(ac.status) AS AuthStatus, ac.sub_status_code, ac.AuthStart, ac.AuthEnd, UPPER(ac.CPT) AS CPT,
    ac.authrow AS AuthLine, dt.date_at AS ServiceDate, ac.FromDate AS CPTFromDate, ac.ToDate AS CPTToDate,
    ac.AuthCPTTotalUnitsAllowed, ac.CustScreenCPTHours, ac.HoursType AS CustScreenHoursType,
    ac.CPTBusDays, ac.AuthBusDays, ac.PerBusDayCPTHours, vis.appointment_guid, vis.DOS_Datetime,
    vis.DOS_Datetime::date AS VisitDOS,vis.appointment_status,
    vis.appointment_type, -- Fix pending deploy to production for task #2448 (CEB 2/7/2025)
    vis.billing_provider_code, vis.billing_provider_category_code,
    vis.rendering_provider_code, vis.rendering_provider_category_code, vis.note_type, vis.UnitType,
    vis.Units, NVL(vis.Units,0) * 0.25 AS UnitHours,
    (CASE WHEN dt.isweekend > 0 THEN 0 ELSE 1 END) AS IsBusDay,
    DATEADD(DAY,-DAYOFWEEK(dt.date_at),dt.date_at) AS WeekStart,
    LEAST(DATEADD(DAY, 6 - DAYOFWEEK(dt.date_at), dt.date_at), ac.AuthEnd),
    CAST(CASE WHEN dt.date_at = vis.DOS_Datetime::date THEN 1 WHEN dt.isweekend = 0 THEN 0 ELSE -1 END AS INTEGER) AS DateGroup,
    DENSE_RANK() OVER (PARTITION BY ac.patient_code, ac.case_number, dt.date_at, ac.cpt ORDER BY insur.bill_code, ac.FromDate) AS FirstIter
FROM AUTHCPTS AS ac
JOIN {{ ref('dm_date') }} AS dt ON dt.date_at BETWEEN ac.FromDate AND ac.ToDate
LEFT JOIN visitdata AS vis ON vis.patient_number = ac.patient_code AND vis.case_code = ac.case_number
    AND vis.DOS_Datetime::date = dt.date_at AND ac.CPT = vis.UnitType
LEFT JOIN {{ref('rtp_ft_patient_insurance')}} AS insur ON insur.guid = ac.insurance_guid
QUALIFY FirstIter = 1
),
dateSeq AS (
SELECT groupByWeek.*, aur2.ServiceDate, aur2.IsBusDay,
    ROW_NUMBER() OVER (PARTITION BY groupByWeek.patient_code, groupByWeek.case_number, groupByWeek.WeekStart ORDER BY aur2.DtGroup DESC, aur2.ServiceDate ASC) AS dr
FROM (
    SELECT aur.patient_Code, aur.case_number, aur.WeekStart,
        COUNT(DISTINCT IFF(aur.IsBusDay > 0,aur.ServiceDate,NULL)) AS BusDayCount,
        --LISTAGG(DISTINCT aur.ServiceDate, ',') WITHIN GROUP (ORDER BY aur.ServiceDate) AS PossibleDates, -- For testing (CEB 2/12/2025)
        --LISTAGG(DISTINCT aur.VisitDOS, ',') WITHIN GROUP (ORDER BY aur.VisitDOS) AS ApptDates, -- For testing (CEB 2/12/2025)
        COUNT(DISTINCT aur.VisitDOS) AS ApptDayCount,
        GREATEST(COUNT(DISTINCT IFF(aur.IsBusDay > 0,aur.ServiceDate,NULL)),COUNT(DISTINCT aur.VisitDOS)) AS DaysComparison
    FROM authutilraw As aur
    --WHERE aur.patient_code = '0920153' -- 3 bus.days from 9/4/2024 to 9/6/2024, w/WeekStart = 9/1/2024 and ApptDates = 9/5/2025 (CEB 2/7/2025)
    GROUP BY aur.patient_Code, aur.case_number, aur.WeekStart
    ORDER BY aur.patient_Code, aur.case_number, aur.WeekStart
) AS groupByWeek
JOIN (
    SELECT ar.patient_code, ar.case_number, ar.WeekStart, ar.ServiceDate, MAX(ar.IsBusDay) AS IsBusDay, MAX(ar.DateGroup) AS DtGroup
    FROM authutilraw AS ar
    GROUP BY ar.patient_code, ar.case_number, ar.WeekStart, ar.ServiceDate
    ) AS aur2 ON aur2.patient_code = groupbyWeek.patient_code AND groupByWeek.case_number = aur2.case_number AND groupByWeek.WeekStart = aur2.WeekStart
QUALIFY dr <= groupByWeek.DaysComparison
),
dailyVisitsPerCPT AS (
SELECT ar.patient_code, ar.case_number, ar.ServiceDate, ar.CPT, GREATEST(COUNT(DISTINCT ar.appointment_guid), 1) AS PerDayDivisor,
GREATEST(COUNT(DISTINCT ar.authguid), 1) AS AuthCount
FROM authutilraw AS ar
JOIN dateSeq AS ds On ds.patient_code = ar.patient_code AND ds.case_number = ar.case_number AND ds.ServiceDate = ar.ServiceDate
GROUP BY ar.patient_code, ar.case_number, ar.ServiceDate, ar.CPT
)
 
SELECT main.patient_code, MAX(main.FirstAuthGUID) AS FirstAuthGUID, MAX(main.FirstAuthNumber) AS FirstAuthNumber,
    MAX(main.FirstAuthCaseNum) AS FirstAuthCaseNum, MAX(main.FirstAuthInsGUID) AS FirstAuthInsGUID, MAX(main.FirstAuthBillCode) AS FirstAuthBillCode,
    MAX(main.FirstAuthStatus) AS FirstAuthStatus, MAX(main.FirstAuthSubStatusCode) AS FirstAuthSubStatusCode,
    MAX(main.FirstAuthStartDt) AS FirstAuthStartDt, MAX(main.FirstAuthEndDt) AS FirstAuthEndDt, MAX(main.CPTFromDate) AS CPTFromDate,
    MAX(main.CPTToDate) AS CPTToDate, MAX(main.FirstAuthCPTTotalUnitsAllowed) AS FirstAuthCPTTotalUnitsAllowed,
    MAX(main.UtilScreenCPTHours) AS UtilScreenCPTHours, MAX(main.UtilScreenHoursType) AS UtilScreenHoursType,
    MAX(main.CPTBusDays) AS CPTBusDays, MAX(main.AuthBusDays) AS AuthBusDays, MAX(main.PerBusDayCPTHours) AS PerBusDayCPTHours,
    main.ServiceDate, main.CPT, SUM(main.UsedHours) AS UsedHours, SUM(main.AuthorizedHours) AS AuthorizedHours
FROM (
SELECT au.patient_code,
    FIRST_VALUE(au.authguid) OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthGUID,
    FIRST_VALUE(au.AuthNumber) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthNumber,
    FIRST_VALUE(au.case_number) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthCaseNum,
    FIRST_VALUE(au.insurance_guid) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthInsGUID,
    FIRST_VALUE(au.bill_code) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthBillCode,
    FIRST_VALUE(UPPER(au.AuthStatus)) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthStatus,
    FIRST_VALUE(au.sub_status_code) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthSubStatusCode,
    FIRST_VALUE(au.AuthStart) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthStartDt,
    FIRST_VALUE(au.AuthEnd) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthEndDt,
    FIRST_VALUE(au.CPTFromDate) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS CPTFromDate,
    FIRST_VALUE(au.CPTToDate) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS CPTToDate,
    FIRST_VALUE(au.AuthCPTTotalUnitsAllowed) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS FirstAuthCPTTotalUnitsAllowed,
    FIRST_VALUE(au.CustScreenCPTHours) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS UtilScreenCPTHours,
    FIRST_VALUE(au.CustScreenHoursType) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) UtilScreenHoursType,
    FIRST_VALUE(au.CPTBusDays) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS CPTBusDays,
    FIRST_VALUE(au.AuthBusDays) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS AuthBusDays,
    FIRST_VALUE(au.PerBusDayCPTHours) RESPECT NULLS OVER (PARTITION BY au.patient_code, au.CPT ORDER BY au.bill_code, au.AuthStart) AS PerBusDayCPTHours,
    au.ServiceDate, au.CPT,
    --SUM(au.UnitHours/dvpc.AuthCount) AS UsedHours, SUM(au.PerBusDayCPTHours/dvpc.PerDayDivisor) AS AuthorizedHours
    COALESCE(au.UnitHours / NULLIF(dvpc.AuthCount,       0), 0) AS UsedHours,
    COALESCE(au.PerBusDayCPTHours / NULLIF(dvpc.PerDayDivisor, 0), 0) AS AuthorizedHours
FROM authutilraw AS au
JOIN dailyvisitspercpt AS dvpc On dvpc.patient_code = au.patient_code AND dvpc.case_number = au.case_number
    AND dvpc.ServiceDate = au.ServiceDate AND dvpc.CPT = au.CPT
 --DS Extending date range from 3 months to 6 months to align with units source   
WHERE au.WeekStart BETWEEN DATEADD(WEEK,-52,LAST_DAY(CURRENT_DATE(),WEEK) - 7) AND DATEADD(WEEK,24,LAST_DAY(CURRENT_DATE(),WEEK) - 7)
    --AND au.CPT IN ('97151','97153','97155','97156')
--GROUP BY au.patient_code, au.ServiceDate, au.CPT
ORDER BY au.patient_code, au.ServiceDate, au.CPT
) AS main
GROUP BY main.patient_code, main.ServiceDate, main.CPT
ORDER BY main.patient_code, main.ServiceDate, main.CPT