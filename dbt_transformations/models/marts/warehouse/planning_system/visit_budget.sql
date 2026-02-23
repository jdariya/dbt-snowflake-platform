{{ config(alias='VISIT_BUDGET') }}

with weekly_stage_data as (
    select distinct
        Budget_File,
        account_name as og_account_name,
        DECODE(ACCOUNT_NAME,
            'Final Visits', 'Total Visits',
            'Visits Final', 'Total Visits',
            ACCOUNT_NAME
        ) as ACCOUNT_NAME,
        Account_Code,
        Level_Code,
        Budget_Value,
        week_start_date as period_start_date,
        'week' as budget_period
    from {{ ref('visit_budget_weekly_vw') }}
    where try_to_number(Level_Code) is not null
        and budget_value is not null
),

monthly_stage_data as (
    SELECT 
        Budget_File,
        Account_Name,
        Account_Code,
        Level_Code,
        Budget_Value,
        datefromparts(Year, Month, 1) as period_start_date,
        'month' as budget_period
    FROM {{ ref('visit_budget_vw') }}
    WHERE Year < 2025
        and Budget_value is not null
        and YEAR = regexp_substr(budget_file, '[0-9]{4,4}')
),

level_map AS (
    SELECT distinct
        Level_Code,
        Level_Name
    FROM {{ref('level_map_vw')}}
    where len(level_code) = 4
        and try_to_number(level_code) is not null
),

locs as (
    select
        x.cost_center as Adaptive_Level_Code,
        x.rt_loc_id as Raintree_Level_Code,
        a.Level_Name,
        x.detail_effective_from_date,
        x.detail_effective_to_date
    from {{ref('org_location_crosswalk')}} as x
    left join LEVEL_MAP as a
        on x.cost_center = a.Level_Code
    where is_child_location = 0
),

weekly_planning_system_budget as (
    select distinct
        wb.Budget_File,
        wb.Account_Name,
        wb.Account_Code,
        wb.Level_Code as Adaptive_Level_Code,
        TO_NUMBER(wb.Budget_Value, 10, 3) AS budget_value,
        wb.period_start_date,
        wb.budget_period
    from weekly_stage_data as wb
),

monthly_planning_system_budget as (
    select distinct
        wb.Budget_File,
        wb.Account_Name,
        wb.Account_Code,
        wb.Level_Code as Adaptive_Level_Code,
        TO_NUMBER(wb.Budget_Value, 10, 3) AS budget_value,
        wb.period_start_date,
        wb.budget_period
    from monthly_stage_data as wb
),

public_holidays AS (
    SELECT
        TO_DATE(DATE) AS Holiday_Date,
        1 as ispublicholiday
    FROM {{ref('public_holiday_calendar') }}
    WHERE
        GEO_ID = 'country/USA'
        AND is_financial = TRUE
        AND holiday_name IN (
            'New Year''s Day',
            'New Year''s Day (Observed)', 
            'Memorial Day', 
            'Independence Day', 
            'Labor Day', 
            'Thanksgiving Day', 
            'Christmas Day',
            'Christmas Day (Observed)'
        )
),

date_spine as (
    select distinct
        v.date_at,
        v.Month,
        v.Year,
        v.firstdayofweek,
        v.lastdayofweek,
        v.firstdayofmonth,
        v.lastdayofmonth,
        iff(
            zeroifnull(v.isweekend) + zeroifnull(ph.ispublicholiday) > 0,
            0,
            1
        ) as is_business_day,
        sum(is_business_day) over (partition by firstdayofweek) as business_days_in_week,
        sum(is_business_day) over (partition by firstdayofmonth) as business_days_in_month
    from {{ref('calendar_dim') }} as v
    left join public_holidays as ph
        on ph.Holiday_Date = v.date_at
),

weekly_budgets as (
    select distinct
        wb.Budget_File,
        ds.date_at as _DATE,
        wb.Account_Name,
        wb.Account_Code,
        wb.Adaptive_Level_Code,
        wb.Budget_Value,
        ds.is_business_day * DIV0(wb.Budget_Value, ds.business_days_in_week) as daily_budget,
        ds.business_days_in_week as adjusted_business_days,
        wb.period_start_date,
        wb.budget_period
    from weekly_planning_system_budget as wb
    inner join date_spine as ds
        on wb.period_start_date = ds.firstdayofweek
    where date_at >= '2025-01-01'
),

monthly_budgets as (
    select distinct
        wb.Budget_File,
        ds.date_at as _DATE,
        wb.Account_Name,
        wb.Account_Code,
        wb.Adaptive_Level_Code,
        wb.Budget_Value,
        ds.is_business_day * DIV0(wb.Budget_Value, ds.business_days_in_month) as daily_budget,
        ds.business_days_in_month as adjusted_business_days,
        wb.period_start_date,
        wb.budget_period
    from monthly_planning_system_budget as wb
    inner join date_spine as ds
        on wb.period_start_date = ds.firstdayofmonth
    where date_at < '2025-01-01'
),

together as (
    select *
    from weekly_budgets
    
    union all
    
    select *
    from monthly_budgets
),

final as (
    select 
        t.Budget_File,
        t._DATE,
        t.Account_Name,
        t.Account_Code,
        t.Adaptive_Level_Code,
        locs.Level_Name,
        locs.Raintree_Level_Code,
        t.Budget_Value,
        t.daily_budget,
        t.adjusted_business_days,
        t.period_start_date,
        t.budget_period
    from together as t
    inner join locs 
        on t.Adaptive_Level_Code = locs.Adaptive_Level_Code
        and t._DATE between locs.detail_effective_from_date and locs.detail_effective_to_date
)

select *
from final
