WITH
patient_no_appt_flags AS (
    SELECT
        av.patient_number,
        CASE WHEN MAX(CASE WHEN dat.week_offset = 0 THEN 1 ELSE 0 END) = 0 THEN 1 ELSE 0 END AS no_appt_this_week_flag,
        CASE WHEN MAX(CASE WHEN dat.week_offset = 1 THEN 1 ELSE 0 END) = 0 THEN 1 ELSE 0 END AS no_appt_next_week_flag
    FROM {{ ref('appointment_visits') }} av
    JOIN {{ ref('dm_date') }} dat ON av.appointment_date = dat.date_at
    WHERE
        av.appointment_status IN ('Checked In', 'Checked Out', 'Appointment')
        AND av.active_patient_flag = 1
        AND av.history_record = 'False'
    GROUP BY av.patient_number
),
case_no_appt_flag AS (
    SELECT
        av.case_index,
        CASE WHEN MAX(CASE WHEN dat.week_offset = 0 THEN 1 ELSE 0 END) = 0 THEN 1 ELSE 0 END AS no_appt_this_week_flag,
        CASE WHEN MAX(CASE WHEN dat.week_offset = 1 THEN 1 ELSE 0 END) = 0 THEN 1 ELSE 0 END AS no_appt_next_week_flag
    FROM {{ ref('appointment_visits') }} av
    JOIN {{ ref('dm_date') }} dat ON av.appointment_date = dat.date_at
    WHERE
        av.appointment_status IN ('Checked In', 'Checked Out', 'Appointment')
        AND av.active_patient_flag = 1
        AND av.history_record = 'False'
    GROUP BY av.case_index
),
latest_appointments AS (
    SELECT
        av.case_index,
        MAX(CASE WHEN av.appointment_status IN ('Appointment', 'Checked In', 'Checked Out') THEN av.appointment_date END) AS latest_appointment_date
    FROM {{ ref('appointment_visits') }} av
    WHERE av.history_record = 'False'
    GROUP BY av.case_index
),
ledger_charge_agg AS (
    SELECT
        orig_ticket_index,
        MAX(rendering_provider_code) AS rendering_provider_code,
        MAX(billing_provider_code) AS billing_provider_code
    FROM {{ ref('ledger_charge_src') }}
    GROUP BY orig_ticket_index
)
SELECT
    APPOINTMENT_DATE AS "Appointment Date",
    APPOINTMENT_TIME AS "Appointment Time",
    TO_TIMESTAMP_NTZ(
        CONCAT(
            TO_CHAR(Appointment_Date, 'YYYY-MM-DD'),
            ' ',
            TO_CHAR(Appointment_Time, 'HH24:MI:SS')
        )
    ) AS "Appointment DateTime",
    APPOINTMENT_HOUR AS "Appointment Hour",
    la.LATEST_APPOINTMENT_DATE AS "Latest Appointment Date",

    -- Provider + Co-Signer Attribution
    av.PROVIDER_CODE AS "Original Provider Code",
    lc.rendering_provider_code AS "Rendering Provider Code (Student)",
    lc.billing_provider_code AS "Billing Provider Code (Co-Signer)",
    CASE 
        WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
        ELSE av.provider_code 
    END AS "Attributed Provider Code",
    CASE 
        WHEN LEFT(av.provider_code, 1) = '5' THEN 'Student (Credited to Co-Signer)'
        ELSE 'Direct Provider'
    END AS "Provider Attribution Type",
    CASE
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '1' THEN 'PT'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '2' THEN 'PTA'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '3' THEN 'OT'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '4' THEN 'COTA'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '5' THEN 'Student'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '6' THEN 'Speech'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '7' THEN 'Behavioral Tech'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '8' THEN 'Other'
        WHEN LEFT(
            CASE 
                WHEN LEFT(av.provider_code, 1) = '5' THEN lc.billing_provider_code
                ELSE av.provider_code
            END, 1) = '9' THEN 'Traveler'
        ELSE 'Unknown/Non-Clinical'
    END AS "Provider Type",

    CASE
        WHEN av.location_code <> av.case_location_code THEN 1 ELSE 0
    END AS "Case Visit Diff Loc Flag",

    APPOINTMENT_TYPE AS "Appointment Type",
    VISIT_TYPE_DESCRIPTION AS "Visit Type Description",
    av.PATIENT_NUMBER AS "Patient Number",
    PROVIDER_CODE AS "Provider Code",
    APPOINTMENT_GUID AS "Appointment Guid",
    av.TICKET_INDEX AS "Ticket Index",
    PROVIDER_NAME_AND_CODE AS "Provider Name and Code",
    av.LOCATION_CODE AS "Location Code", 
    av.case_location_code AS "Case Location Code",
    APPOINTMENT_STATUS AS "Appointment Status",
    av.CASE_INDEX AS "Case Index",
    av.CASE_CODE AS "Case Code",
    av.CASE_PREFIX AS "Case Prefix",
    NO_SHOW AS "No Show",
    CANCEL AS "Cancel",
    CANCEL_REASON AS "Cancel Reason",
    CANCEL_COMMENT AS "Cancel Comment",
    LAST_MINUTE_RESCHEDULE AS "Last Minute Reschedule",
    NOTE_SIGN_DATE AS "Note Sign Date",
    NOTE_CREATED_BY AS "Note Created By",
    NOTE_DESC AS "Note Desc",
    LAST_MINUTE_CANCEL AS "Last Minute Cancel",
    ARRIVAL_RATE_NUMERATOR AS "Arrival Rate Numerator",
    ARRIVAL_RATE_DENOMINATOR AS "Arrival Rate Denominator",
    CASE WHEN NEW_PATIENT_APPOINTMENT = 'True' THEN 1 ELSE 0 END AS "New Patient Appointment",
    FUTURE_SCHEDULE_FLAG AS "Future Schedule Flag",
    CASE_STATUS AS "Case Status",
    CASE_STATUS_DESCRIPTION AS "Case Status Description",
    CASE_CREATE_DATE AS "Case Create Date",
    FIRST_EVALUATION_DATE AS "First Evaluation Date",
    NEXT_VISIT_DATE AS "Next Visit Date",
    CASE_TYPE_CODE AS "Case Type Code",
    CASE_TYPE_DESCRIPTION AS "Case Type Description",
    PRIMARY_INSURANCE_PLAN_NAME AS "Primary Insurance Plan Name",
    PRIMARY_INSURANCE_STATE AS "Primary Insurance State",
    PRIMARY_INSURANCE_FINANCIAL_CLASS AS "Primary Insurance Financial Class",
    PRIMARY_INSURANCE_NETWORK_STATUS AS "Primary Insurance Network Status",
    av.PRIMARY_FINANCIAL_CLASS AS "Primary Financial Class",
    SECONDARY_INSURANCE_PLAN_NAME AS "Secondary Insurance Plan Name",
    SECONDARY_INSURANCE_STATE AS "Secondary Insurance State",
    SECONDARY_INSURANCE_FINANCIAL_CLASS AS "Secondary Insurance Financial Class",
    SECONDARY_INSURANCE_NETWORK_STATUS AS "Secondary Insurance Network Status",
    av.SECONDARY_FINANCIAL_CLASS AS "Secondary Financial Class",
    HISTORY_RECORD AS "History Record",
    "IE Lag" AS "IE Lag",
    "IE Lag < 48hrs Flag" AS "IE Lag < 48hrs Flag",
    "% IE Lag < 48hrs Denominator" AS "% IE Lag < 48hrs Denominator",
    CORE_UNITS AS "Core Units",
    UNITS AS "Units",
    LEDGER_VISIT_COUNT AS "Ledger Visit Count",
    AQUATIC_THERAPY_UNITS AS "Aquatic Therapy Units",
    MANUAL_THERAPY AS "Manual Therapy",
    THERAPEUTIC_ACTIVITY_TA_UNITS AS "Therapeutic Activity (TA) Units",
    NEURO_MUSCULAR_RE_ED_NM_UNITS AS "Neuro Muscular Re-Ed (NM) Units",
    THERAPEUTIC_EXERCISE_TE_UNITS AS "Therapeutic Exercise (TE) Units",
    SELF_CARE_UNITS AS "Self Care Units",
    OTHER_CORE_UNITS AS "Other Core Units",
    CORE_UNITS_SPEECH_FILTER AS "Core Units Speech Filter",
    _KEY AS "Key",
    _KEY2 AS "Key2",
    av.DEPARTMENT_CODE AS "Department Code",
    ACTIVE_PATIENT_FLAG AS "Active Patient Flag",
    NON_VISIT AS "Non Visit Flag",
    CASE WHEN av.primary_financial_class = 'Work Comp' THEN 1 ELSE NULL END AS "Work Comp Flag",
    CASE WHEN LEFT(av.Case_Code, 2) = 'FC' THEN 1 ELSE NULL END AS "FCE Flag",
    CASE
        WHEN LEFT(av.Case_Code, 2) IN ('WP', 'WO', 'WC') 
             AND av.primary_financial_class = 'Work Comp' THEN 'Work Conditioning Only'
        WHEN primary_Insurance_financial_class = 'WC' 
             OR LEFT(av.Case_Code, 2) IN ('WP', 'WO', 'WC') THEN 'All Workers Comp'
        ELSE NULL
    END AS "Work Comp Category",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
        THEN datediff('day', appointment_date, current_date())
    END AS "Unsigned Days Elapsed",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
             AND datediff('day', appointment_date, current_date()) > 2 THEN 1
    END AS "Unsigned Notes Over 2 Days Flag",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
             AND datediff('day', appointment_date, current_date()) <= 2 THEN '0-2'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
             AND datediff('day', appointment_date, current_date()) BETWEEN 3 AND 5 THEN '3-5'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
             AND datediff('day', appointment_date, current_date()) BETWEEN 6 AND 8 THEN '6-8'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND Note_Sign_Date IS NULL 
             AND datediff('day', appointment_date, current_date()) >= 9 THEN '9+'
    END AS "Unsigned Notes Days Elapsed Group",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
        THEN datediff('day', appointment_date, NOTE_SIGN_DATE)
    END AS "Note Signed Days Elapsed",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND datediff('day', appointment_date, NOTE_SIGN_DATE) <= 2 THEN 1
    END AS "Note Signed 2 Days Or Less Numerator",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') THEN 1
    END AS "Note Signed 2 Days Or Less Denominator",
    CASE
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND datediff('day', appointment_date, NOTE_SIGN_DATE) <= 2 THEN '0-2'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND datediff('day', appointment_date, NOTE_SIGN_DATE) BETWEEN 3 AND 5 THEN '3-5'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND datediff('day', appointment_date, NOTE_SIGN_DATE) BETWEEN 6 AND 8 THEN '6-8'
        WHEN appointment_status IN ('Checked In', 'Checked Out') 
             AND datediff('day', appointment_date, NOTE_SIGN_DATE) >= 9 THEN '9+'
    END AS "Note Signed Days Elapsed Group",
    loc2.Adaptive_Service_Line AS "Adaptive Service Lines",
    pf.no_appt_this_week_flag AS "No Appt This Week Flag (Patient)",
    pf.no_appt_next_week_flag AS "No Appt Next Week Flag (Patient)",
    cf.no_appt_this_week_flag AS "No Appt This Week Flag (Case)",
    cf.no_appt_next_week_flag AS "No Appt Next Week Flag (Case)"

FROM {{ ref('appointment_visits') }} av
INNER JOIN {{ ref('rtp_dm_location_i00255') }} AS loc
    ON loc.code = av.location_code
    AND loc.is_advanced_behavior_analysis = FALSE
    AND loc.is_early_intervention = FALSE
LEFT JOIN {{ ref('rtp_dm_location') }} AS loc1
    ON loc1.code = av.location_code
LEFT JOIN {{ ref('org_location_crosswalk') }} AS loc2
    ON loc2.rt_loc_id = av.location_code
LEFT JOIN patient_no_appt_flags pf
    ON av.patient_number = pf.patient_number
LEFT JOIN case_no_appt_flag cf
    ON av.case_index = cf.case_index
LEFT JOIN latest_appointments la
    ON av.case_index = la.case_index
LEFT JOIN ledger_charge_agg lc   -- Co-signer logic with deduplication aggregation
    ON lc.orig_ticket_index = av.appointment_guid

WHERE loc2.planning_system_service_line <> 'Schools'
