WITH Hours AS (
    -- 1. Create standard hourly spine (0-23)
    SELECT seq4() AS hour_val
    FROM TABLE(GENERATOR(ROWCOUNT => 24))
),

Shift_Boundaries AS (
    -- 2. PRE-PROCESSING SCHEDULE:
    -- Convert "Block + Minutes" into "Shift Start/End" (Open to Close)
    SELECT
        provider_code,
        CAST(DATETIME AS DATE) as shift_date,
        -- Earliest block start
        MIN(DATETIME) as SHIFT_START_TIME,
        -- Latest block end (Start + Minutes)
        MAX(DATEADD(minute, MINUTES, DATETIME)) as SHIFT_END_TIME
    FROM {{ ref('rtp_ft_provider_schedule')}}
    WHERE DATETIME::DATE >= '2024-01-01' and DATETIME::DATE<= DATEADD(days, 90, CURRENT_DATE)
    GROUP BY
        provider_code,
        CAST(DATETIME AS DATE)

),

Appointments_Formatted AS (
    -- 3. PRE-PROCESSING APPOINTMENTS:
    -- Convert "Start + Length" into "Start/End" timestamps
    SELECT
        provider_code,
        DATETIME as APPT_START,
        DATEADD(minute, LENGTH, DATETIME) as APPT_END,
        -- We calculate duration here to avoid divide-by-zero errors later
        NULLIF(LENGTH, 0) as DURATION_MINUTES
    FROM {{ ref('rtp_ft_appointment')}}
    WHERE not IS_HISTORY_RECORD
    and STATUS_CODE is not null AND
    DATETIME::DATE >= '2024-01-01' and DATETIME::DATE<= DATEADD(days, 90, CURRENT_DATE)

),

Provider_Hourly_Schedule AS (
    -- 4. Expand the aggregated Shift into Hourly Buckets
    SELECT
        sb.provider_code,
        sb.shift_date,
        h.hour_val as hour_of_day,
        -- Define the bucket boundaries (e.g., 08:00 to 09:00)
        DATEADD(hour, h.hour_val, sb.shift_date) as bucket_start,
        DATEADD(hour, h.hour_val + 1, sb.shift_date) as bucket_end
    FROM Shift_Boundaries sb
    JOIN Hours h
        -- Logic: Keep hour if it falls within the derived Shift Start/End
        ON h.hour_val >= EXTRACT(HOUR FROM sb.SHIFT_START_TIME)
        AND h.hour_val < EXTRACT(HOUR FROM sb.SHIFT_END_TIME)
)

-- 5. Final Join and Calculation
SELECT
    phs.provider_code,
    phs.shift_date,
    phs.hour_of_day,

    -- "Provider X saw 0.5 visits from 3:00 PM - 4:00 PM"
    SUM(
        CASE
            WHEN a.provider_code IS NULL THEN 0
            ELSE
                -- (Overlap Duration in Minutes) / (Total Appt Length)
                DATEDIFF(minute,
                    GREATEST(a.APPT_START, phs.bucket_start), -- Clamped Start
                    LEAST(a.APPT_END, phs.bucket_end)         -- Clamped End
                )
                /
                a.DURATION_MINUTES::FLOAT
        END
    ) as partial_visit_count

FROM Provider_Hourly_Schedule phs
LEFT JOIN Appointments_Formatted a
    ON phs.provider_code = a.provider_code
    -- Overlap Logic: Appt Start is before Bucket End AND Appt End is after Bucket Start
    AND a.APPT_START < phs.bucket_end
    AND a.APPT_END   > phs.bucket_start
GROUP BY
    phs.provider_code,
    phs.shift_date,
    phs.hour_of_day
ORDER BY
    phs.provider_code,
    phs.shift_date,
    phs.hour_of_day