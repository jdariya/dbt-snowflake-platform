{{ config(
    alias='SCHEDULE_CAPACITY',
    materialized='table'
)}}

/*
    Attempt at re-working the Schedule Capacity logic with the issue of appointments scheduled OUTSIDE
    of the configure schedule alloted times AND getting the query refactored to deal with performance. (CEB 8/20/2024)
*/
-- Second refactor to optimize the joins and improve large-scale performance in DBT (CEB 8/20/24)
-- Third refactor to optimize the joins and improve large-scale performance in DBT (CEB 3/14/25)
-- Complete rework of schedule_capacity: (ATC 2025-08-08)
    -- Update aggregation from minutes to days, improving compute time and reducing cost
    -- Logic to account for horizontal time compression with canceled and utilized minutes

WITH 
-- Base provider date ranges
provider_dates AS (
    SELECT DISTINCT
        code AS provider_code,
        DATEADD(year, -1, DATE_TRUNC('year', CURRENT_DATE())) AS valid_from_date,
        IFNULL(effective_to_date, DATEADD(month, 12, CURRENT_DATE())) AS valid_to_date
    FROM {{ ref('rtp_dm_provider') }}
),

-- Calendar minutes within valid date ranges
calendar_slots AS (
    SELECT DISTINCT
        c.date_at,
        p.provider_code
    FROM {{ ref('calendar_dim') }} c
    CROSS JOIN provider_dates p
    WHERE c.date_at BETWEEN p.valid_from_date AND p.valid_to_date
),

-- Provider schedule slots
provider_schedule AS (
    SELECT 
        provider_code,
        datetime AS slot_start,
        DATEADD(minute, minutes, datetime) AS slot_end,
        appointment_type_code,
        location_code,
        time_unit,
        id AS schedule_id,
        double_booked_appointments,
        minutes AS slot_length
    FROM {{ ref('rtp_ft_provider_schedule') }}
    WHERE location_code IS NOT NULL
    AND NVL(appointment_type_code, '') NOT IN ('NOTES', 'COMM')
),

scheduled_minutes AS (
    SELECT
        provider_code,
        location_code,
        slot_start::date AS schedule_date,
        SUM(slot_length) AS slot_minutes
    FROM provider_schedule
    GROUP BY provider_code, location_code, schedule_date
),

-- Appointment types with non-visit flag
appointment_types AS (
    SELECT 
        code AS type_code,
        CASE WHEN NVL(limit, '') = 'NV' THEN 1 ELSE 0 END AS is_non_visit
    FROM {{ ref('rtp_dm_appointment_type') }}
),

-- Scheduled appointments
appointments AS (
    SELECT
        provider_code,
        datetime AS appt_start,
        DATEADD(minute, length, datetime) AS appt_end,
        location_code,
        id AS appointment_id,
        type_code AS appointment_type,
        patient_code,
        status_code,
        length AS appointment_length,
        is_history_record,
    FROM {{ ref('rtp_ft_appointment') }}
    WHERE type_code NOT IN ('NOTES', 'COMM')
    AND is_history_record = FALSE
),

appt_counts AS (
    SELECT
        appointment_id,
        provider_code,
        location_code,
        patient_code,
        appt_start,
        status_code,
        appointment_length,
        COUNT(*) OVER (PARTITION BY provider_code, appt_start) AS total_appts_at_time
    FROM appointments
),

valid_visits AS (
    SELECT
        appointment_id,
        provider_code,
        location_code,
        patient_code,
        appt_start::date AS appt_date,
        status_code,
        appointment_length
    FROM appt_counts
    WHERE
        UPPER(status_code) IN ('I', 'O')
        OR (
            UPPER(status_code) = 'C'
            AND total_appts_at_time > 1
        )
),

visit_counts AS (
    SELECT
        provider_code,
        location_code,
        patient_code,
        appointment_id,
        appt_date,
        status_code
    FROM valid_visits
    GROUP BY provider_code, location_code, patient_code, appointment_id, appt_date, status_code
),

utilized_appts AS (
    SELECT
        a.provider_code,
        a.location_code,
        a.appt_start::date AS appt_date,
        a.appt_start,
        MAX(a.appt_end) AS appt_end
    FROM appointments AS a
    LEFT JOIN appointment_types AS at ON a.appointment_type = at.type_code
    WHERE (status_code IN ('I', 'O') OR status_code IS NULL)
        AND a.patient_code IS NOT NULL
        AND at.is_non_visit = 0
    GROUP BY a.provider_code, a.location_code, a.appt_start::date, a.appt_start
),

utilized_appt_events AS (
    SELECT
        provider_code,
        location_code,
        appt_start::date AS appt_date,
        appt_start AS event_time,
        1 AS delta
    FROM utilized_appts

    UNION ALL

    SELECT
        provider_code,
        location_code,
        appt_start::date AS appt_date,
        appt_end AS event_time,
        -1 AS delta
    FROM utilized_appts
),

utilized_ordered_events AS (
    SELECT DISTINCT
        provider_code,
        location_code,
        appt_date,
        event_time,
        SUM(delta) OVER (
            PARTITION BY provider_code, location_code, appt_date
            ORDER BY event_time, delta desc
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS active_count
    FROM utilized_appt_events
),

utilized_span_durations AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        event_time AS span_start,
        LEAD(event_time) OVER (PARTITION BY provider_code, location_code, appt_date ORDER BY event_time) AS span_end,
        active_count
    FROM utilized_ordered_events
),

filtered_utilized_spans AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        span_start,
        span_end,
        active_count
    FROM utilized_span_durations
    WHERE active_count > 0
        AND span_end IS NOT NULL
        AND span_end > span_start
),

utilized_with_lag AS (
    SELECT *,
        LAG(span_end) OVER (
            PARTITION BY provider_code, location_code, appt_date
            ORDER BY span_start
        ) AS prev_span_end
    FROM filtered_utilized_spans
),

utilized_grouped AS (
    SELECT *,
        SUM(CASE WHEN span_start > prev_span_end THEN 1 ELSE 0 END)
            OVER (PARTITION BY provider_code, location_code, appt_date ORDER BY span_start) as grp
    FROM utilized_with_lag
),

collapsed_spans AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        MIN(span_start) AS span_start,
        MAX(span_end) AS span_end
    FROM utilized_grouped
    WHERE span_end > span_start
    GROUP BY provider_code, location_code, appt_date, grp
),

final_utilized_minutes AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        SUM(DATEDIFF(minute, span_start, span_end)) AS total_scheduled_minutes
    FROM collapsed_spans
    GROUP BY provider_code, location_code, appt_date
),

canceled_appts AS (
    SELECT
        provider_code,
        location_code,
        appt_start::date AS appt_date,
        appt_start,
        appt_end
    FROM appointments
    WHERE status_code = 'C'
),

canceled_events AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        appt_start AS event_time,
        1 AS delta
    FROM canceled_appts

    UNION ALL

    SELECT
        provider_code,
        location_code,
        appt_date,
        appt_end AS event_time,
        -1 AS delta
    FROM canceled_appts
),

canceled_ordered_events AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        event_time AS event_time,
        delta,
        SUM(delta) OVER (
            PARTITION BY provider_code, location_code, appt_date
            ORDER BY event_time
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS active_count
    FROM canceled_events
),

canceled_span_durations AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        event_time AS span_start,
        LEAD(event_time) OVER (PARTITION BY provider_code, location_code, appt_date ORDER BY event_time) AS span_end,
        active_count
    FROM canceled_ordered_events
),

final_canceled_minutes_no_overlap AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        span_start,
        span_end,
        SUM(DATEDIFF(minute, span_start, span_end)) AS canceled_minutes
    FROM canceled_span_durations
    WHERE active_count = 1
        AND span_end IS NOT NULL
    GROUP BY provider_code, location_code, appt_date, span_start, span_end
),

canceled_utilized_overlaps AS (
    SELECT
        c.provider_code,
        c.location_code,
        c.appt_date,
        GREATEST(c.span_start, u.span_start) AS overlap_start,
        LEAST(c.span_end, u.span_end) AS overlap_end
    FROM final_canceled_minutes_no_overlap c
    JOIN filtered_utilized_spans u
        ON c.provider_code = u.provider_code
        AND c.location_code = u.location_code
        AND c.appt_date = u.appt_date
        AND c.span_end > u.span_start
        AND c.span_start < u.span_end
),

canceled_with_overlap_minutes AS (
    SELECT
        c.provider_code,
        c.location_code,
        c.appt_date,
        SUM(DATEDIFF(MINUTE, c.span_start, c.span_end)) AS total_canceled_minutes,
        COALESCE(SUM(DATEDIFF(MINUTE, o.overlap_start, o.overlap_end)), 0) AS overlap_minutes
    FROM final_canceled_minutes_no_overlap c
    LEFT JOIN canceled_utilized_overlaps o
        ON c.provider_code = o.provider_code
        AND c.location_code = o.location_code
        AND c.appt_date = o.appt_date
        AND o.overlap_start >= c.span_start
        AND o.overlap_end <= c.span_end
    GROUP BY c.provider_code, c.location_code, c.appt_date
),

final_canceled_minutes AS (
    SELECT
        provider_code,
        location_code,
        appt_date,
        GREATEST(total_canceled_minutes - overlap_minutes, 0) AS canceled_minutes
    FROM canceled_with_overlap_minutes
)
    
-- Final combined query
SELECT
    c.provider_code AS ProvCode,
    COALESCE(ps.location_code, a.location_code) AS LocCode,
    c.date_at AS DOS,
    MIN(ps.slot_start) AS SlotStartOriginal,
    MAX(ps.slot_end) AS SlotEndOriginal,
    MAX(ps.appointment_type_code) AS SlotTypeCode,
    MAX(at.is_non_visit) AS NonVisitSlotType,
    MAX(sm.slot_minutes) AS SlotMinutes,
    fum.total_scheduled_minutes AS TotalScheduledMinutes,
    fcm.canceled_minutes AS CanceledSlotMinutes,
    COUNT(DISTINCT CASE 
        WHEN vc.appointment_id IS NOT NULL 
        AND vc.patient_code IS NOT NULL
        THEN vc.appointment_id
    END) AS VerticalSlots, -- tally of the vertslots for the day
    COUNT(DISTINCT CASE 
        WHEN vc.appointment_id IS NOT NULL 
        AND vc.patient_code IS NOT NULL
        THEN vc.appointment_id
    END) AS HorizontalSlots, -- tally of the horizontal slots for the day
    MAX(at.is_non_visit) AS VertAllotedNonPatIer, -- duplicate column with NonVisitSlotType; need both?
    COUNT(DISTINCT CASE 
        WHEN at.is_non_visit = 1 
        AND (a.appointment_id IS NULL OR a.patient_code IS NULL) 
        THEN c.date_at 
    END) AS VertNonPatMinutes,
    SUM(CASE 
        WHEN at2.is_non_visit = 1 
        OR (a.patient_code IS NULL AND a.appointment_id IS NOT NULL) 
        THEN 1 
        ELSE 0 
    END) AS HorizontalNonPatMinutes,
    MAX(COALESCE(ps.double_booked_appointments, 1)) as double_booked, -- duplicate column with HorizontalSlots and HorizontalAllotedMinutes? Need all three?
    COUNT(DISTINCT CASE 
        WHEN UPPER(vc.status_code) IN ('I', 'O')
        THEN vc.appointment_id 
    END) AS Visits,
    COUNT(DISTINCT vc.appointment_id) AS ScheduledAppts,
    COUNT(DISTINCT CASE 
        WHEN UPPER(a.status_code) = 'C'
        THEN a.appointment_id 
    END) AS Cancels,
    COUNT(DISTINCT CASE 
        WHEN UPPER(a.status_code) = 'N'
        THEN a.appointment_id 
    END) AS NoShows
FROM calendar_slots c
LEFT JOIN provider_schedule ps ON 
    ps.provider_code = c.provider_code
    AND c.date_at = ps.slot_start::date
LEFT JOIN appointment_types at ON 
    at.type_code = ps.appointment_type_code
LEFT JOIN appointments a ON 
    a.provider_code = c.provider_code
    AND c.date_at = a.appt_start::date
LEFT JOIN appointment_types at2 ON 
    at2.type_code = a.appointment_type
LEFT JOIN {{ ref('calendar_dim') }} as calendar ON c.date_at = calendar.date_at
LEFT JOIN scheduled_minutes sm ON
    c.date_at = sm.schedule_date
    AND ps.provider_code = sm.provider_code
    AND ps.location_code = sm.location_code
LEFT JOIN visit_counts vc ON
    vc.appt_date = c.date_at
    AND vc.provider_code = ps.provider_code
    AND vc.location_code = ps.location_code
LEFT JOIN final_utilized_minutes fum ON
    c.date_at = fum.appt_date
    AND ps.provider_code = fum.provider_code
    AND ps.location_code = fum.location_code
LEFT JOIN final_canceled_minutes fcm ON
    c.date_at = fcm.appt_date
    AND ps.provider_code = fcm.provider_code
    AND ps.location_code = fcm.location_code
WHERE COALESCE(ps.location_code, a.location_code) is NOT NULL
AND c.date_at BETWEEN calendar.SAMEDAYLASTYEAR AND calendar.samedaynextyear
GROUP BY
    c.provider_code,
    COALESCE(ps.location_code, a.location_code),
    c.date_at,
    sm.slot_minutes,
    fum.total_scheduled_minutes,
    fcm.canceled_minutes