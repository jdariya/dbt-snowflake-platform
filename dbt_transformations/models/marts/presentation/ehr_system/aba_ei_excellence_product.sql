WITH ei_prov_cat_list AS (
-- Lists out the provider category codes for those associated with EI (CEB 6/13/2024)
-- - Should be considered for EI situations that extend outside of EI locations
    SELECT DISTINCT TRIM(value, '"') AS EIProvCatCode
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'EIPVC'
),
ABA_97151_apts AS (
    SELECT DISTINCT TRIM(value, '"') AS ABAAppt_97151
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BCBAE'
),
ABA_97153_apts AS (
    SELECT DISTINCT TRIM(value, '"') AS ABAAppt_97153
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BTDAY'
),
ABA_97155_apts AS (
    SELECT DISTINCT TRIM(value, '"') AS ABAAppt_97155
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BCBAS'
),
ABA_97156_apts AS (
    SELECT DISTINCT TRIM(value, '"') AS ABAAppt_97156
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BCBAP'
),
BCBA_cpts AS (
    SELECT DISTINCT TRIM(value, '"') AS BCBACpts
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BCHRS'
),
BT_cpts AS (
    SELECT DISTINCT TRIM(value, '"') AS BTCpts
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'BTHRS'
),
Group_cpts AS (
    SELECT DISTINCT TRIM(value, '"') AS GroupCpts
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(cust.description_2, ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'GRHRS'
),
first_treatment AS (
    SELECT DISTINCT TRIM(value, '"') AS First_Treatment
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(
            CONCAT_WS(' ', cust.description_2, NVL(cust.description_3, ''), NVL(cust.description_4, ' ')), ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'EIFTA'
),
actual_eval AS (
    SELECT DISTINCT TRIM(value, '"') AS Actual_Eval
    FROM {{ ref('rtp_dm_custom_table_value') }} AS cust, LATERAL FLATTEN(input => SPLIT(
            CONCAT_WS(' ', cust.description_2, NVL(cust.description_3, ''), NVL(cust.description_4, ' ')), ' '))
    WHERE cust.custom_table_code = 'RPTFL' AND cust.code = 'EIAEA' AND NVL(TRIM(value, '"'), '') <> ''
),
dedupe AS (
    SELECT vis.*, av.*, ROW_NUMBER() OVER (PARTITION BY av.appointment_guid ORDER BY vis.create_datetime DESC) AS rn
    FROM {{ ref('rtp_ft_visit') }} AS vis JOIN {{ ref('rtp_lk_appointment_visit') }} AS av ON av.visit_guid = vis.guid
),
appointcreate AS ( 
    SELECT ct.guid, MAX(ct.create_datetime) AS CREATE_DATETIME, MAX(create_user_code) AS CREATE_USER_CODE 
    FROM {{ ref('rtp_ft_appointment_create') }} AS ct 
    GROUP BY ct.guid 
),
rprov AS (
    WITH ranked_records AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY code ORDER BY id DESC) AS rn
        FROM {{ ref('rtp_dm_provider') }}
    )
    SELECT *
    FROM ranked_records
    WHERE rn = 1
),
lc AS (
    SELECT 
    lgr.patient_code AS PatNum
    ,IFNULL(apt.datetime,lgr.service_date) AS DOS_DateTime
    ,lgr.case_number AS CaseCode
    ,lgr.location_code AS LocCode
    ,MAX(lc.treating_provider_code) AS TreatingProvCode
    ,MAX(rendProv.CATEGORY_CODE) AS TreatingProvCatCode
    ,MAX(lgr.billing_provider_code) AS BillingProvCode
    ,MAX(billProv.CATEGORY_CODE) AS BillingProvCatCode
    ,MAX(vis.note_type) as NoteType
    ,sum(lc.UNITS) as Visit_Units
    ,sum( case when lc.cpt_code in ('92507') then lc.UNITS else 0 end) as Units_92507
    ,sum( case when lc.cpt_code in ('92523') then lc.UNITS else 0 end) as Units_92523
    ,sum( case when lc.cpt_code in ('92610') then lc.UNITS else 0 end) as Units_92610
    ,sum( case when lc.cpt_code in ('96112') then lc.UNITS else 0 end) as Units_96112
    ,sum( case when lc.cpt_code in ('97110') then lc.UNITS else 0 end) as Units_97110
    ,sum( case when lc.cpt_code in ('97151') then lc.UNITS else 0 end) as Units_97151
    ,sum( case when lc.cpt_code in ('97153') then lc.UNITS else 0 end) as Units_97153
    ,sum( case when lc.cpt_code in ('97155') then lc.UNITS else 0 end) as Units_97155
    ,sum( case when lc.cpt_code in ('97156') then lc.UNITS else 0 end) as Units_97156
    ,sum( case when lc.cpt_code in ('97162') then lc.UNITS else 0 end) as Units_97162
    ,sum( case when lc.cpt_code in ('97166') then lc.UNITS else 0 end) as Units_97166
    ,sum( case when lc.cpt_code in ('97530') then lc.UNITS else 0 end) as Units_97530
    ,sum( case when lc.cpt_code in ('99366') then lc.UNITS else 0 end) as Units_99366
    ,sum( case when lc.cpt_code in ('99499') then lc.UNITS else 0 end) as Units_99499
    ,sum( case when lc.cpt_code in ('ABASP') then lc.UNITS else 0 end) as Units_ABASP
    ,sum( case when lc.cpt_code in ('NOBIL') then lc.UNITS else 0 end) as Units_NOBIL
    ,sum( case when lc.cpt_code in ('T1013') then lc.UNITS else 0 end) as Units_T1013
    ,sum( case when lc.cpt_code in ('T1027') then lc.UNITS else 0 end) as Units_T1027
    ,sum( case when lc.cpt_code in ('W0019') then lc.UNITS else 0 end) as Units_W0019
    ,sum( case when lc.cpt_code in ('W0020') then lc.UNITS else 0 end) as Units_W0020
    ,sum( case when lc.cpt_code in ('W4407') then lc.UNITS else 0 end) as Units_W4407
    ,sum( case when bcbaCPTs.BCBACpts IS NOT NULL then lc.UNITS ELSE 0 end) as BCBA_Grouping_Units
    ,sum( case when btCPTs.BTCpts IS NOT NULL then lc.UNITS ELSE 0 end) as BT_Grouping_Units
    ,sum( case when groupCPTs.GroupCpts IS NOT NULL then lc.UNITS ELSE 0 end) as Group_Grouping_Units
    ,max(vis.MINUTES) AS NoteMinutes
    ,sum(lgr.visit) as Ledger_Visit_Count
    ,max(apt.type_code) as ApptTypeCode
    ,max(lc.place_of_service_code) as POSCode
    ,max(lgr.visit_guid) as VisitNoteIndex
    ,MAX(aptV.APPOINTMENT_GUID) AS AppointmentIndex
    FROM {{ ref('rtp_ft_ledger_new') }} AS lgr JOIN {{ ref('rtp_ft_ledger_charge') }} AS lc ON lc.guid = lgr.ledger_item_guid
    LEFT JOIN BCBA_cpts AS bcbaCPTs ON bcbaCPTs.BCBACpts = lc.cpt_code
    LEFT JOIN BT_cpts AS btCPTs ON btCPTs.BTCpts = lc.cpt_code
    LEFT JOIN Group_cpts AS groupCPTs ON groupCPTs.GroupCpts = lc.cpt_code
    LEFT JOIN {{ ref('rtp_ft_visit') }} AS vis ON vis.guid = lgr.visit_guid
    LEFT JOIN {{ ref('rtp_lk_appointment_visit') }} AS aptV ON aptV.VISIT_GUID = vis.guid 
    LEFT JOIN {{ ref('rtp_ft_appointment') }} AS apt ON apt.guid = aptV.APPOINTMENT_GUID AND apt.is_history_record = FALSE
    LEFT JOIN {{ ref('rtp_dm_provider') }} AS rendProv ON rendProv.CODE = lc.treating_provider_code
    LEFT JOIN {{ ref('rtp_dm_provider') }} AS billProv ON billProv.CODE = lgr.billing_provider_code
    LEFT JOIN {{ ref('rtp_dm_location_i00255') }} AS loc ON loc.code = lgr.location_code
    LEFT JOIN ei_prov_cat_list AS eiCats ON eiCats.EIProvCatCode = IFNULL(billProv.CATEGORY_CODE, rendProv.CATEGORY_CODE)
    WHERE lgr.service_date::date BETWEEN DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE()))
        AND DATEADD(DAY, 7 - DAYOFWEEK(CURRENT_DATE()) + CASE WHEN DAYOFWEEK(CURRENT_DATE()) < 7 THEN 0 ELSE 7 END, CURRENT_DATE())
        AND (loc.is_advanced_behavior_analysis = TRUE OR loc.is_early_intervention = TRUE OR eiCats.EIProvCatCode IS NOT NULL)
    GROUP BY 
        lgr.patient_code, IFNULL(apt.datetime, lgr.service_date), lgr.case_number, lgr.location_code, lc.treating_provider_code
),
had_cte AS (
    SELECT
        rsched.guid,
        MAX(rsched.history_action_datetime) AS History_Action_Datetime
    FROM {{ ref('rtp_ft_appointment') }} AS rsched
    GROUP BY  rsched.guid
)


SELECT
     TO_DATE(rsched.datetime) AS Appointment_Date
    ,TO_TIME(rsched.datetime) AS Appointment_Time
    ,rsched.datetime AS Appointment_DateTime
    ,LEFT(TO_TIME(rsched.datetime),2) AS Appointment_Hour
    ,MAX(TO_DATE(rsched.datetime)) over (partition by rsched.patient_code, ftcase.guid order by cast(rsched.patient_code as varchar(50)) asc) AS Latest_Appointment_Date
    ,rsched.type_code AS Appointment_Type
    ,atyp.name as Visit_Type_Description
    ,rsched.patient_code AS Patient_Number
    ,rsched.provider_code AS Provider_Code
    ,rsched.id as id
    ,rsched.guid as Appointment_GUID
    ,appointvisit.visit_guid AS Ticket_Index
    ,rprov.last_name || ', ' || rprov.first_name || '-' || TO_VARCHAR(rprov.code) AS Provider_Name_and_Code
    ,rsched.location_code AS Location_Code
    ,loc.is_advanced_behavior_analysis AS Is_ABA_Related
     ,CASE WHEN loc.is_early_intervention = TRUE OR eiProvCats.EIProvCatCode IS NOT NULL THEN TRUE ELSE FALSE END AS Is_EI_Related
     ,CASE WHEN first_treatment.first_treatment IS NULL THEN FALSE ELSE TRUE END AS First_Treatment
     ,CASE WHEN actual_eval.actual_eval IS NULL THEN FALSE ELSE TRUE END AS Actual_Eval
    ,apps.name AS Appointment_Status
    ,ftcase.guid AS Case_Index --check this, changed from rcase.guid
    ,rsched.case_number AS Case_Code
    ,rsched.discipline_code AS Case_Prefix
    ,CASE WHEN rsched.status_code = 'N' AND rsched.is_history_record = FALSE THEN 1 ELSE 0 END AS No_Show
    ,CASE WHEN rsched.status_code = 'C' AND rsched.is_history_record = FALSE THEN 1 ELSE 0 END AS Cancel
    ,appcancel.code as Cancel_Reason
    ,appcancel.comment as Cancel_Comment
    ,CASE
        WHEN (rsched.flag_code = 'R' OR rsched.flag_code IS NULL)
            AND (atyp.limit NOT IN ('NV', 'BLOCK') OR atyp.limit IS NULL)
            AND rsched.history_action IN ('RSL RESCHEDULE', 'RESCHEDULE')
            AND DATEDIFF(MINUTE, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) <= 1440 THEN 1
        ELSE 0
    END as Last_Minute_Reschedule
    ,visit.sign_datetime as Note_Sign_Date
    ,visit.note_type as Note_Desc
    ,--MAX
    (CASE
        WHEN rsched.status_code = 'C'
            AND appcancel.code != 'CLERR'
            AND rsched.is_history_record = false
            AND (atyp.limit IS NULL OR atyp.limit NOT IN ('NV', 'BLOCK'))
            AND DATEDIFF(MINUTE, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) <= 1440 THEN 1
        WHEN rsched.status_code = 'C'
            AND rsched.history_action IN ('DELETE', 'DELETE2', 'RSL DELETE')
            AND (atyp.limit IS NULL OR atyp.limit NOT IN ('NV', 'BLOCK'))
            AND appcancel.code != 'CLERR' THEN 1
        ELSE 0
    END) as Last_Minute_Cancel
    ,CASE
        WHEN DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400
            AND rsched.status_code = 'C'
            AND IFNULL(appcancel.code, '') NOT IN ('ERROR', 'CANER')
            AND rsched.is_history_record = 0 THEN 1
        WHEN rsched.status_code = 'N' AND rsched.is_history_record = 0 THEN 1
        WHEN WEEKOFYEAR(rsched.datetime) <> WEEKOFYEAR(rsched.reschedule_datetime)
            AND DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400
            AND rsched.reschedule_datetime > TO_DATE(rsched.datetime) -- needs to datetime::date
            AND rsched.history_action = 'RESCHEDULE' THEN 1
        WHEN appcancel.code = 'CANER' AND rsched.is_history_record = 1
            AND DATEDIFF(SECOND, rsched.datetime, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime)) > -86400 THEN 1
        ELSE 0
    END AS Arrival_Rate_Numerator
    ,CASE
        WHEN DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < 86400
            AND rsched.status_code = 'C'
            AND IFNULL(appcancel.code, '') NOT IN ('CANER')
            AND rsched.is_history_record = 0 THEN 1
        WHEN rsched.status_code = 'N' AND rsched.is_history_record = 0 THEN 1
        WHEN rsched.status_code IN ('I', 'O') AND rsched.is_history_record = FALSE THEN 1
        WHEN WEEKOFYEAR(rsched.datetime) <> WEEKOFYEAR(rsched.reschedule_datetime)
            AND (DATEDIFF(SECOND, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime), rsched.datetime) < '86400')
            AND rsched.reschedule_datetime > TO_DATE(rsched.datetime)
            AND rsched.history_action = 'RESCHEDULE' THEN 1
        WHEN appcancel.code = 'CANER' AND rsched.is_history_record = 1
            AND DATEDIFF(SECOND, rsched.datetime, IFNULL(rsched.history_action_datetime,had.History_Action_Datetime)) > -86400 THEN 1
        ELSE 0
    END AS Arrival_Rate_Denominator
    ,atyp.is_new_patient AS New_Patient_Appointment
    ,CASE
        WHEN (
            TO_DATE(rsched.datetime) = MAX(TO_DATE(rsched.datetime)) OVER (PARTITION BY rsched.patient_code, ftcase.guid ORDER BY cast(rsched.patient_code AS VARCHAR(50)) ASC)
            AND MAX(TO_DATE(rsched.datetime)) OVER (PARTITION BY rsched.patient_code, ftcase.guid ORDER BY cast(rsched.patient_code AS VARCHAR(50)) ASC) > CAST(GETDATE() AS DATE)
            AND IFNULL(rsched.status_code,'P') = 'P' -- check this
            ) THEN 1
        ELSE 0
    END AS Future_Schedule_Flag
    ,ftcase.status_code AS Case_Status
    ,casestat.name AS Case_Status_Description
    ,TO_DATE(ftcase.create_datetime) AS Case_Create_Date
    ,ftcase.first_evaluation_date AS First_Evaluation_Date
    ,ftcase.next_visit_date AS Next_Visit_Date
    ,ftcase.type_code AS Case_Type_Code
    ,primary_ins.name AS Primary_Insurance_Plan_Name
    ,primary_ins.state_code AS Primary_Insurance_State
    ,primary_ins.financial_class_code AS Primary_Insurance_Financial_Class
    ,insurcat.name AS Primary_Insurance_Network_Status -- This is the insurance category in Raintree; keeping naming for consistency (CEB 7/1/2024)
    ,prifclass.name AS Primary_Financial_Class
    ,secondary_ins.name AS Secondary_Insurance_Plan_Name
    ,secondary_ins.state_code AS Secondary_Insurance_State
    ,secondary_ins.financial_class_code AS Secondary_Insurance_Financial_Class
    ,secinsurcat.name AS Secondary_Insurance_Network_Status -- This is the insurance category in Raintree; keeping naming for consistency (CEB 7/1/2024)
    ,secfclass.name AS Secondary_Financial_Class
    ,rsched.is_history_record AS History_Record
    ,IFNULL(lc.TreatingProvCode,rprov.code) AS Rendering_Provider_Code
    ,IFNULL(lc.TreatingProvCatCode,rprov.category_code) AS Rendering_Provider_Category_Code
    ,lc.BillingProvCode AS Billing_Provider_Code
    ,lc.BillingProvCatCode AS Billing_Provider_Category_Code
    ,lc.NoteType AS Note_Type
    ,lc.Visit_Units AS Visit_Units_Total
    ,lc.Units_92507 AS Units_92507
    ,lc.Units_92523 AS Units_92523
    ,lc.Units_92610 AS Units_92610
    ,lc.Units_96112 AS Units_96112
    ,lc.Units_97110 AS Units_97110
    ,lc.Units_97151 AS Units_97151
    ,CASE WHEN apts97151.ABAAppt_97151 IS NOT NULL AND loc.is_advanced_behavior_analysis = TRUE THEN rsched.length / 15.0 END AS Units_By_ABAAppt_97151
    ,lc.Units_97153 AS Units_97153
    ,CASE WHEN apts97153.ABAAppt_97153 IS NOT NULL AND loc.is_advanced_behavior_analysis = TRUE THEN rsched.length / 15.0 END AS Units_By_ABAAppt_97153
    ,lc.Units_97155 AS Units_97155
    ,CASE WHEN apts97155.ABAAppt_97155 IS NOT NULL AND loc.is_advanced_behavior_analysis = TRUE THEN rsched.length / 15.0 END AS Units_By_ABAAppt_97155
    ,lc.Units_97156 AS Units_97156
    ,CASE WHEN apts97156.ABAAppt_97156 IS NOT NULL AND loc.is_advanced_behavior_analysis = TRUE THEN rsched.length / 15.0 END AS Units_By_ABAAppt_97156
    ,lc.Units_97162 AS Units_97162
    ,lc.Units_97166 AS Units_97166
    ,lc.Units_97530 AS Units_97530
    ,lc.Units_99366 AS Units_99366
    ,lc.Units_99499 AS Units_99499
    ,lc.Units_ABASP AS Units_ABASP
    ,lc.Units_NOBIL AS Units_NOBIL
    ,lc.Units_T1013 AS Units_T1013
    ,lc.Units_T1027 AS Units_T1027
    ,lc.Units_W0019 AS Units_W0019
    ,lc.Units_W0020 AS Units_W0020
    ,lc.Units_W4407 AS Units_W4407
    ,lc.BCBA_Grouping_Units AS BCBA_Grouping_Units
    ,lc.BT_Grouping_Units AS BT_Grouping_Units
    ,lc.Group_Grouping_Units AS Group_Grouping_Units
    ,lc.NoteMinutes AS Note_Minutes
    ,lc.Ledger_Visit_Count AS Ledger_Visit_Count
    ,lc.POSCode AS POS_Code
    ,lc.VisitNoteIndex AS Visit_Note_GUID
    ,CONCAT(TO_DATE(rsched.datetime),rsched.location_code,rsched.provider_code) AS _Key
    ,CONCAT(TO_DATE(rsched.datetime),rsched.location_code) AS _Key2
    ,loc.department_code AS Department_Code
FROM {{ ref('rtp_ft_appointment') }} AS rsched
LEFT JOIN {{ ref('case_data') }}  AS ftcase ON ftcase.patient_code = rsched.patient_code AND ftcase.number = rsched.case_number
LEFT JOIN {{ ref('rtp_dm_case_status') }}  AS casestat ON casestat.code = ftcase.status_code
LEFT JOIN {{ ref('rtp_dm_case_type') }}  AS casetype ON casetype.code = ftcase.type_code AND casetype.discipline_code = LEFT(rsched.case_number,2)
LEFT JOIN {{ ref('rtp_dm_appointment_type') }}  AS atyp ON atyp.code = rsched.type_code
LEFT JOIN dedupe appointvisit on rsched.guid = appointvisit.appointment_guid and appointvisit.rn = 1
LEFT JOIN rprov ON rprov.code = rsched.provider_code --temporary changes made in cte
LEFT JOIN {{ ref('rtp_ft_appointment_cancel') }} AS appcancel ON appcancel.guid = rsched.guid
LEFT JOIN {{ ref('rtp_ft_visit') }} AS visit ON visit.guid = appointvisit.visit_guid
LEFT JOIN appointcreate ON appointcreate.guid = rsched.guid --temp changes made in cte
--LEFT JOIN case_data_dyn AS rcase ON rcase.patient_code = rsched.patient_code AND rcase.number = rsched.case_number
LEFT JOIN {{ ref('rtp_lk_case_payor') }} AS payor ON payor.case_guid = ftcase.guid
LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS pins ON payor.primary_insurance_guid = pins.guid
LEFT JOIN {{ref('rtp_dm_insurance') }} AS primary_ins ON primary_ins.code = pins.insurance_code
LEFT JOIN {{ref('rtp_dm_insurance_category')}} AS insurcat ON insurcat.code = primary_ins.category_code
LEFT JOIN {{ref('rtp_dm_financial_class')}} AS prifclass ON prifclass.code = primary_ins.financial_class_code
LEFT JOIN {{ ref('rtp_ft_patient_insurance') }} AS sec_pins ON payor.secondary_insurance_guid = sec_pins.guid
LEFT JOIN {{ref('rtp_dm_insurance') }} AS secondary_ins ON secondary_ins.code = sec_pins.insurance_code
LEFT JOIN {{ref('rtp_dm_insurance_category')}} AS secinsurcat ON secinsurcat.code = secondary_ins.category_code
LEFT JOIN {{ref('rtp_dm_financial_class')}} AS secfclass ON secfclass.code = secondary_ins.financial_class_code
LEFT JOIN {{ref('calendar_dim')}} AS cal ON cal.DATE_AT = TO_DATE(rsched.datetime)
LEFT JOIN {{ ref('rtp_dm_location_i00255') }}  AS loc ON loc.code = rsched.location_code
LEFT JOIN {{ ref('rtp_dm_appointment_status') }} AS apps ON apps.code = rsched.status_code
LEFT JOIN lc ON lc.AppointmentIndex = rsched.guid AND rsched.is_history_record = FALSE
-- LEFT JOIN ledger_visit_count -- Rendered moot by visit aggregate in LC sub-table (CEB 6/26/2024)
LEFT JOIN ei_prov_cat_list AS eiProvCats ON eiProvCats.EIProvCatCode = COALESCE(lc.BillingProvCatCode,lc.TreatingProvCatCode,rprov.category_code)
LEFT JOIN had_cte AS had ON had.guid = rsched.guid
LEFT JOIN ABA_97151_apts AS apts97151 ON apts97151.ABAAppt_97151 = rsched.type_code
LEFT JOIN ABA_97153_apts AS apts97153 ON apts97153.ABAAppt_97153 = rsched.type_code
LEFT JOIN ABA_97155_apts AS apts97155 ON apts97155.ABAAppt_97155 = rsched.type_code
LEFT JOIN ABA_97156_apts AS apts97156 ON apts97156.ABAAppt_97156 = rsched.type_code
LEFT JOIN first_treatment ON first_treatment.First_Treatment = rsched.type_code
LEFT JOIN actual_eval ON actual_eval.actual_eval = rsched.type_code
WHERE rsched.datetime BETWEEN DATEADD(YEAR, -2, DATE_TRUNC('YEAR', CURRENT_DATE())) --@CurrentDate
                           AND DATEADD(MONTH, 6, CURRENT_DATE()) -- @EndDate
    AND IFNULL(rsched.patient_code,'0000000') <> '0000000'
    AND ((IFNULL(rsched.status_code,' ') IN ('C','I','O','N',' ') AND rsched.is_history_record = FALSE) OR
        (rsched.history_action = 'CANCEL' AND appcancel.code = 'CANER') OR (rsched.history_action = 'RESCHEDULE' AND rsched.is_history_record = TRUE))
    AND UPPER(IFNULL(atyp.limit,'')) <> 'NV'
    AND (loc.is_advanced_behavior_analysis = TRUE OR loc.is_early_intervention = TRUE OR eiProvCats.EIProvCatCode IS NOT NULL)