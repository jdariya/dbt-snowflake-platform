WITH appointment_stats AS (
    SELECT 
        appoint.location_code,
        loc.region,
        loc.area,
        loc.territory,
        cal.year,
        cal.weekofyear,
        DATEADD(day, -1, cal.firstdayofweek) AS firstdayofweek,
        DATEADD(day, -1, cal.lastdayofweek) AS lastdayofweek,
        COUNT(
        CASE 
        WHEN appoint.history_record = FALSE 
        AND (appoint.case_index <> '' or appoint.case_index is not null)
        AND appoint.appointment_status in ('Checked In', 'Checked Out', 'Appointment', 'Cancel', 'No Show') THEN appoint.case_index END
        ) AS Scheduled_Visits, -- This originally had a distinct
        
        COUNT(
        CASE 
        WHEN appoint.history_record = FALSE 
        AND (appoint.case_index <> '' or appoint.case_index is not null)
        AND appoint.appointment_status in ('Checked In', 'Checked Out', 'Appointment', 'Cancel', 'No Show')
        AND appoint.new_patient_appointment = 1 THEN appoint.case_index END
        ) AS scheduled_new_patients,
        
        COUNT(
        CASE 
        WHEN appoint.history_record = FALSE 
        AND (appoint.case_index <> '' or appoint.case_index is not null)
        AND appoint.appointment_date < CURRENT_DATE()
        AND appoint.appointment_status in ('Checked In', 'Checked Out') THEN appoint.case_index END
        ) AS kept_visits,
        
        COUNT(
           CASE 
        WHEN appoint.history_record = FALSE 
        AND (appoint.case_index <> '' or appoint.case_index is not null)
        AND appoint.appointment_date < CURRENT_DATE()
        AND appoint.appointment_status in ('Checked In', 'Checked Out')
        AND appoint.new_patient_appointment = 1 THEN appoint.case_index END
        ) AS kept_new_patients,

        COUNT(
            CASE
            WHEN appoint.appointment_status in ('Cancel', 'No Show')
            AND appoint.appointment_date < CURRENT_DATE()
            AND (appoint.case_index <> '' or appoint.case_index is not null)
            AND appoint.history_record = FALSE THEN appoint.case_index END
        ) AS missed_visits,

        -- COUNT(
        --     CASE
        --         WHEN (appoint.appointment_status = 'Checked In' OR appoint.appointment_status = 'Checked Out') and appoint.non_visit = 0 THEN 1
        --         ELSE NULL
        --     END
        -- ) AS occurred_visits,

        
        -- CASE
        --     WHEN COUNT(appoint.appointment_date) = 0 THEN 0
        --     ELSE 
        --          CAST(
        --             (COUNT(appoint.appointment_date) - COUNT(
        --                 CASE
        --                     WHEN appoint.appointment_status = 'Checked In' OR appoint.appointment_status = 'Checked Out' THEN 1
        --                     ELSE NULL
        --                 END
        --             )) AS FLOAT
        --         ) / CAST(COUNT(appoint.appointment_date) AS FLOAT)  * 100 
        -- END AS drop_rate_percentage,

        SUM(
        CASE
            WHEN appoint.appointment_date < CURRENT_DATE() THEN appoint.arrival_rate_numerator
            ELSE 0
        END) as arrival_rate_numerator,
        
        SUM(
        CASE
            WHEN appoint.appointment_date < CURRENT_DATE() THEN appoint.arrival_rate_denominator
            ELSE 0
        END
        ) as arrival_rate_denominator,
        
        COUNT(
            CASE
            WHEN appoint.appointment_status in ('Cancel')
            AND (appoint.case_index <> '' or appoint.case_index is not null)
            AND appoint.history_record = FALSE THEN appoint.case_index END
        ) AS cancel_visits,

        COUNT(
            CASE
            WHEN appoint.appointment_status in ('No Show')
            AND (appoint.case_index <> '' or appoint.case_index is not null)
            AND appoint.history_record = FALSE THEN appoint.case_index END
        ) AS no_show_visits,

        COUNT(
            DISTINCT CASE
            WHEN appoint.appointment_status in ('Reschedule')
            AND (appoint.case_index <> '' or appoint.case_index is not null) THEN appoint.case_index END
        ) AS reschedule_visits,
        
        -- CAST(SUM(appoint.arrival_rate_numerator) / NULLIF(COUNT(appoint.appointment_date), 0) AS FLOAT) * 100 AS ARRIVAL_RATE_NUMERATOR_PERCENTAGE,
        -- CAST(SUM(appoint.arrival_rate_denominator) / NULLIF(COUNT(appoint.appointment_date), 0) AS FLOAT) * 100 AS ARRIVAL_RATE_DENOMINATOR_PERCENTAGE,
        -- CAST(SUM(appoint.cancel) / NULLIF(COUNT(appoint.appointment_date), 0) AS FLOAT) * 100 AS Cancel_percentage,
        -- CAST(SUM(appoint.no_show) / NULLIF(COUNT(appoint.appointment_date), 0) AS FLOAT) * 100 AS no_show_percentage,
        -- CAST(Sum(appoint.last_minute_reschedule)/ NULLIF( COUNT(DISTINCT CASE WHEN appoint.history_record = FALSE AND appoint.patient_number IS NOT NULL THEN appoint.appointment_guid END), 0) AS FLOAT) * 100 AS last_minute_reschedule_percentage
        
    FROM 
        {{ref('rtp_dm_location_i00255')}} loc
    INNER JOIN 
        {{ref('appointment_visits')}} appoint 
    ON 
        appoint.location_code = loc.code
    INNER JOIN
        {{ref('calendar_dim')}} cal
    ON
        TO_DATE(appoint.appointment_date) = cal.date_at
    GROUP BY
        appoint.location_code,
        loc.region,
        loc.area,
        loc.territory,
        cal.year,
        cal.weekofyear,
        DATEADD(day, -1, cal.firstdayofweek),
        DATEADD(day, -1, cal.lastdayofweek)
),
-- Subquery to calculate the total budget for each date range
visit_budget_stats AS (
    SELECT
        a.location_code,
        a.year,
        a.weekofyear,
        a.firstdayofweek,
        a.lastdayofweek,
        sum(budget.daily_budget) AS weekly_budget,
        budget.budget_file
    FROM
        appointment_stats a
    LEFT JOIN
        {{ref('visit_budget')}} budget
    ON 
        budget.ehr_system_level_code = a.location_code
        AND budget._date BETWEEN a.firstdayofweek AND a.lastdayofweek
    GROUP BY
        a.location_code,
        a.year,
        a.weekofyear,
        a.firstdayofweek,
        a.lastdayofweek,
        budget.budget_file
),

np_budget_stats AS (
    SELECT
        a.location_code,
        a.year,
        a.weekofyear,
        a.firstdayofweek,
        a.lastdayofweek,
        sum(budget.daily_budget) AS weekly_budget,
        budget.budget_file
    FROM
        appointment_stats a
    LEFT JOIN
        {{ref('new_patient_budget')}} budget
    ON 
        budget.ehr_system_level_code = a.location_code
        AND budget._date BETWEEN a.firstdayofweek AND a.lastdayofweek
    GROUP BY
        a.location_code,
        a.year,
        a.weekofyear,
        a.firstdayofweek,
        a.lastdayofweek,
        budget.budget_file
)


-- Main query to join the results
SELECT
    a.location_code,
    a.region,
    a.area,
    a.territory,
    a.year,
    a.weekofyear,
    a.firstdayofweek,
    a.lastdayofweek,
    a.Scheduled_Visits,
    a.scheduled_new_patients,
    CASE 
        WHEN a.scheduled_visits = 0 THEN 0 
        ELSE (a.scheduled_new_patients/a.scheduled_visits) * 100 
    END AS scheduled_new_patients_relative_to_scheduled_percentage,

    a.kept_visits,
    a.kept_new_patients,

    CASE 
        WHEN a.kept_visits = 0 THEN 0 
        ELSE (a.kept_new_patients/a.kept_visits) * 100 
    END AS kept_new_patients_relative_to_kept_percentage,

    a.missed_visits,
    CASE 
        WHEN a.arrival_rate_denominator = 0 THEN 0 
        ELSE (1 - (a.arrival_rate_numerator/a.arrival_rate_denominator)) * 100 
    END AS Arrival_rate,

    CASE 
        WHEN a.scheduled_visits = 0 THEN 0 
        ELSE ((a.scheduled_visits - a.kept_visits)/a.scheduled_visits) * 100 
    END AS drop_rate,

    CASE 
        WHEN a.scheduled_visits = 0 THEN 0 
        ELSE (a.cancel_visits/a.scheduled_visits) * 100 
    END AS cancel_percentage,

    CASE 
        WHEN a.scheduled_visits = 0 THEN 0 
        ELSE (a.no_show_visits/a.scheduled_visits) * 100 
    END AS no_show_percentage,

    CASE 
        WHEN a.scheduled_visits = 0 THEN 0 
        ELSE (a.reschedule_visits/a.scheduled_visits) * 100 
    END AS reschedule_percentage,
    
    -- a.drop_rate_percentage, -- Remove or get a formula to put here
    -- a.ARRIVAL_RATE_NUMERATOR_PERCENTAGE,
    -- a.ARRIVAL_RATE_DENOMINATOR_PERCENTAGE,
    -- a.Cancel_percentage,
    -- a.no_show_percentage,
    -- a.last_minute_reschedule_percentage,
    COALESCE(b.weekly_budget, 0) AS visit_weekly_budget,
    COALESCE(c.weekly_budget, 0) AS new_patient_weekly_budget,
    REPLACE(b.BUDGET_FILE, '.parquet', '') as Budget_File,
    CAST(a.scheduled_visits / NULLIF(b.weekly_budget, 0) AS FLOAT) * 100 AS scheduled_relative_to_visit_budget_percentage
FROM
    appointment_stats a
LEFT JOIN
    visit_budget_stats b
ON
    a.location_code = b.location_code
    AND a.year = b.year
    AND a.weekofyear = b.weekofyear
    and a.firstdayofweek = b.firstdayofweek
LEFT JOIN
    np_budget_stats c
ON
    a.location_code = c.location_code
    AND a.year = c.year
    AND a.weekofyear = c.weekofyear
    and a.firstdayofweek = c.firstdayofweek
    and c.budget_file = b.budget_file
--where a.territory = 'Mid-Atlantic' and a.firstdayofweek = '2024-02-05'
ORDER BY
    a.location_code,
    a.year,
    a.weekofyear