WITH base_calendar AS (
    SELECT
        cd.* EXCLUDE holidaytext,
        COALESCE(cd.holidaytext, ph.holiday_name) as holidayname
    FROM {{ ref('calendar_dim') }} cd
    LEFT JOIN {{ ref('public_holiday_calendar') }} ph
    ON cd.date_at = ph.date
    AND ph.iso_alpha2 = 'US'
    AND ph.subdivision is NULL
    AND ph.is_financial = TRUE
),
full_calendar AS (
    SELECT
        *,
        TO_CHAR(date_at, 'MMMM') as month_long,
        DATEDIFF(DAY, current_date, date_at) AS day_offset,
        DATEDIFF('week', 
             DATEADD('day', -DAYOFWEEK(current_date), current_date),     -- Sunday of current week
             DATEADD('day', -DAYOFWEEK(date_at), date_at)  -- Sunday of date_at week
        ) AS week_offset,
        DATEDIFF(MONTH, DATE_TRUNC('MONTH', current_date), DATE_TRUNC('MONTH', date_at)) AS month_offset,
        DATEDIFF(QUARTER, DATE_TRUNC('QUARTER', current_date), DATE_TRUNC('QUARTER', date_at)) AS quarter_offset,
        DATEDIFF(YEAR, DATE_TRUNC('YEAR', current_date), DATE_TRUNC('YEAR', date_at)) AS year_offset,
        CASE
            WHEN DAYOFWEEKISO(date_at) IN (6,7) THEN 0 -- Weekend
            WHEN holidayname IS NOT NULL THEN 0 -- Holiday
            ELSE 1 -- Business Day
        END AS is_business_day,
        CASE
            WHEN DAYOFWEEKISO(date_at) NOT IN (6,7)
            AND holidayname IS NULL
            THEN
                ROW_NUMBER() OVER(
                    PARTITION BY YEAR, MONTH,
                    CASE
                        WHEN DAYOFWEEKISO(date_at) NOT IN (6,7) 
                        AND holidayname IS NULL THEN 1
                        ELSE 0
                    END
                ORDER BY date_at)
        END AS business_day_of_month
    FROM
        base_calendar
)
SELECT
    *
FROM
    full_calendar
ORDER BY
    date_at