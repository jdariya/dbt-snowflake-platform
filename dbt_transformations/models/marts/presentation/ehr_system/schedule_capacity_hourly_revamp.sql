{{ config(
    alias='SCHEDULE_CAPACITY_HOURLY_REVAMP',
    materialized='table'
)}}

WITH
-- Base provider date ranges
provider_dates AS (
    SELECT DISTINCT
        code AS provider_code,
        DATEADD(year, -1, DATE_TRUNC('year', CURRENT_DATE())) AS valid_from_date,
        IFNULL(effective_to_date, DATEADD(month, 12, CURRENT_DATE())) AS valid_to_date
    FROM {{ ref('rtp_dm_provider') }}
),

hours AS (
    SELECT seq4() AS hour_val
    FROM TABLE(GENERATOR(ROWCOUNT => 24))
),

-- Provider schedule slots
provider_schedule AS (
    SELECT 
        provider_code,
        datetime::date AS shift_date,
        MIN(DATETIME) as slot_start,
        MAX(DATEADD(minute, minutes, datetime)) AS slot_end,
        appointment_type_code,
        location_code,
        time_unit,
        id AS schedule_id,
        double_booked_appointments,
        minutes AS slot_length
    FROM {{ ref('rtp_ft_provider_schedule') }}
    WHERE location_code IS NOT NULL
    AND NVL(appointment_type_code, '') NOT IN ('NOTES', 'COMM')
    group by provider_code, datetime::date, appointment_type_code, location_code, time_unit, id, double_booked_appointments, minutes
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
        NULLIF(length, 0) AS appointment_length,
        is_history_record
    FROM {{ ref('rtp_ft_appointment') }}
    WHERE type_code NOT IN ('NOTES', 'COMM')
    AND is_history_record = FALSE
),

-- Calculate scheduled minutes per provider/location/day/hour
provider_hourly_schedule AS (
    SELECT 
        ps.provider_code,
        ps.location_code,
        ps.slot_start::date AS day_dt,
        HOUR(DATE_TRUNC('hour', ps.slot_start)) + h.hour_val AS hour_of_day,
        ps.slot_start AS slot_start,
        ps.slot_end AS slot_end,
        -- Calculate minutes within this hour only
        DATEDIFF('minute',
            GREATEST(
                ps.slot_start,
                DATEADD(hour, h.hour_val, DATE_TRUNC('hour', ps.slot_start))
            ),
            LEAST(
                ps.slot_end,
                DATEADD(hour, h.hour_val + 1, DATE_TRUNC('hour', ps.slot_start))
            )
        ) AS scheduled_minutes
    FROM provider_schedule ps
    -- Expand to cover all hours the schedule spans
    LEFT JOIN provider_dates pd ON ps.provider_code = pd.provider_code
    CROSS JOIN hours h
    WHERE DATEADD(hour, h.hour_val, DATE_TRUNC('hour', ps.slot_start)) < ps.slot_end
        AND h.hour_val <= DATEDIFF('hour', DATE_TRUNC('hour', ps.slot_start), ps.slot_end)
),

-- Expand appointments to hour-level segments
appointment_hours AS (
    SELECT 
        a.appointment_id,
        a.provider_code as provider_code,
        a.location_code as location_code,
        a.appt_start as appt_start,
        a.appt_end as appt_end,
        a.status_code as status_code,
        DATE_TRUNC('day', a.appt_start) AS day_dt,
        HOUR(DATE_TRUNC('hour', a.appt_start)) + h.hour_val AS hour_of_day,
        -- Calculate minutes this appointment uses in THIS specific hour
        DATEDIFF('minute',
            GREATEST(
                a.appt_start, 
                DATEADD(hour, h.hour_val, DATE_TRUNC('hour', a.appt_start))
            ),
            LEAST(
                a.appt_end, 
                DATEADD(hour, h.hour_val + 1, DATE_TRUNC('hour', a.appt_start))
            )
        ) AS minutes_in_hour
    FROM appointments a
    LEFT JOIN provider_dates pd ON a.provider_code = pd.provider_code
    CROSS JOIN hours h
    WHERE DATEADD(hour, h.hour_val, DATE_TRUNC('hour', a.appt_start)) < a.appt_end
        AND h.hour_val <= DATEDIFF('hour', DATE_TRUNC('hour', a.appt_start), a.appt_end)
),

-- Create 1-minute slots for detecting true overlaps
appointment_minutes AS (
    SELECT DISTINCT
        ah.appointment_id,
        ah.provider_code,
        ah.location_code,
        ah.day_dt,
        ah.hour_of_day,
        ah.status_code,
        DATEADD(minute, m.seq, 
            GREATEST(
                ah.appt_start,
                DATE_TRUNC('hour', DATEADD(hour, ah.hour_of_day - HOUR(DATE_TRUNC('hour', ah.appt_start)), DATE_TRUNC('hour', ah.appt_start)))
            )
        ) AS minute_slot
    FROM appointment_hours ah
    CROSS JOIN (SELECT seq4() AS seq FROM TABLE(GENERATOR(ROWCOUNT => 60))) m
    WHERE m.seq < ah.minutes_in_hour
),

-- Identify which appointments cover each minute and deduplicate
deduplicated_minutes AS (
    SELECT 
        provider_code,
        location_code,
        day_dt,
        hour_of_day,
        minute_slot,
        -- Check if any appointment in this minute is valid
        MAX(CASE 
            WHEN (status_code IN ('I', 'O') OR status_code IS NULL) THEN 1 ELSE 0 
        END) AS has_valid_appt,
        -- Check if all appointments in this minute are canceled
        MIN(CASE 
            WHEN status_code IN ('C') THEN 1 ELSE 0 
        END) AS all_canceled,
        -- Count distinct valid appointments in this minute
        COUNT(DISTINCT CASE 
            WHEN (status_code IN ('I', 'O') OR status_code IS NULL)
            THEN appointment_id 
        END) AS valid_appts_in_minute
    FROM appointment_minutes
    GROUP BY 1, 2, 3, 4, 5
),

-- Aggregate back to appointment level for visit counts
appointment_overlaps AS (
    SELECT 
        ah.appointment_id,
        ah.provider_code,
        ah.location_code,
        ah.day_dt,
        ah.hour_of_day,
        ah.appt_start,
        ah.appt_end,
        ah.status_code,
        ah.minutes_in_hour
    FROM appointment_hours ah
),

-- Aggregate to provider/location/day/hour level
hourly_metrics AS (
    SELECT 
        phs.provider_code,
        phs.location_code,
        phs.day_dt,
        phs.hour_of_day,
        phs.slot_start,
        phs.slot_end,
        phs.scheduled_minutes,
        
        -- Utilized minutes: count distinct unique minutes where valid appointments exist
        COUNT(DISTINCT CASE 
            WHEN dm.has_valid_appt = 1 THEN dm.minute_slot
        END) AS utilized_minutes,
        
        -- Canceled minutes: count distinct unique minutes where ALL appointments were canceled
        COUNT(DISTINCT CASE 
            WHEN dm.all_canceled = 1 THEN dm.minute_slot
        END) AS canceled_minutes,

        -- Scheduled Visit Count: all distinct appointments, regardless of status
        COUNT(DISTINCT ao.appointment_id) AS scheduled_visit_count,
        
        -- Valid visit count: distinct non-canceled appointments
        COUNT(DISTINCT CASE 
            WHEN ao.status_code NOT IN ('C') 
            THEN ao.appointment_id 
        END) AS valid_visit_count,
        
        -- Fractional visit count: utilized minutes / 60
        ROUND(COUNT(DISTINCT CASE 
            WHEN dm.has_valid_appt = 1 THEN dm.minute_slot
        END) / 60.0, 2) AS fractional_visit_count
        
    FROM provider_hourly_schedule phs
    LEFT JOIN deduplicated_minutes dm
        ON phs.provider_code = dm.provider_code
        AND phs.location_code = dm.location_code
        AND phs.day_dt = dm.day_dt
        AND phs.hour_of_day = dm.hour_of_day
    LEFT JOIN appointment_overlaps ao
        ON phs.provider_code = ao.provider_code
        AND phs.location_code = ao.location_code
        AND phs.day_dt = ao.day_dt
        AND phs.hour_of_day = ao.hour_of_day
    GROUP BY 1, 2, 3, 4, 5, 6, 7
)

-- Final output: one row per provider/location/day/hour
SELECT 
    provider_code AS ProvCode,
    location_code AS LocCode,
    day_dt::date as DOS,
    slot_start AS SlotStartOriginal,
    slot_end AS SlotEndOriginal,
    timestamp_ntz_from_parts(YEAR(day_dt), MONTH(day_dt), DAY(day_dt), hour_of_day, 0, 0) AS SlotTime,
    scheduled_minutes AS SlotMinutes,
    utilized_minutes AS TotalScheduledMinutes,
    canceled_minutes AS CanceledMinutes,
    scheduled_visit_count AS ScheduledVisitCount,
    valid_visit_count AS ValidVisitCount,
    fractional_visit_count AS FractionalVisitCount,
    scheduled_minutes - utilized_minutes - canceled_minutes AS UnusedMinutes,
    CASE 
        WHEN scheduled_minutes > 0 
        THEN ROUND(100.0 * utilized_minutes / scheduled_minutes, 2)
        ELSE 0 
    END AS UtilizationPct
FROM hourly_metrics
WHERE scheduled_minutes > 0  -- Only show hours where provider was scheduled
ORDER BY day_dt, hour_of_day, provider_code, location_code