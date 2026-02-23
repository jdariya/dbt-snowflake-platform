{{ config(alias='PLANNING_SYSTEM_BUDGET_FOR_POWERBI') }}

with source as (
    select 
        a.EHR_SYSTEM_LEVEL_CODE AS RT_Location_Code,
        a.planning_system_level_code as Adaptive_Level_Code,
        a.level_name as Adaptive_Level_Name,
        a._DATE,
        CASE
            WHEN dl.is_advanced_behavior_analysis = FALSE 
                AND dl.is_early_intervention = FALSE
                AND a.ACCOUNT_NAME = 'Total Visits'
            THEN a.DAILY_BUDGET
            ELSE null
        END AS visit_budget,
        case
            when a.ACCOUNT_NAME = 'Total NP'
            then a.DAILY_BUDGET
            ELSE NULL
        end AS New_Patient_Budget,
        CASE
            WHEN (dl.is_advanced_behavior_analysis = TRUE
                OR dl.is_early_intervention = TRUE)
                AND a.account_name = 'Total Units'
            THEN a.daily_units
            ELSE NULL
        END AS unit_budget,
        CASE
            WHEN (dl.is_advanced_behavior_analysis = TRUE
                OR dl.is_early_intervention = TRUE)
                AND a.account_name = 'Total Units'
            THEN a.daily_units
            WHEN dl.is_advanced_behavior_analysis = FALSE 
                AND dl.is_early_intervention = FALSE
                AND a.ACCOUNT_NAME = 'Total Visits'
            THEN a.DAILY_BUDGET
        END AS unit_or_visit_budget,
        CASE 
            WHEN (dl.is_advanced_behavior_analysis = TRUE
                OR dl.is_early_intervention = TRUE)
                AND a.account_name = 'Total Units'
            THEN 'Units'
            WHEN dl.is_advanced_behavior_analysis = FALSE 
                AND dl.is_early_intervention = FALSE
                AND a.ACCOUNT_NAME = 'Total Visits'
            THEN 'Visits'
        END AS unit_of_measure,
        CASE 
            WHEN a.budget_period = 'week'
            THEN a.adjusted_business_days
            ELSE NULL
        END as Business_Days_in_Week,
        CASE 
            WHEN a.budget_period = 'month'
            THEN a.adjusted_business_days
            ELSE NULL
        END as Business_Days_in_Month,
        CONCAT(a._DATE, a.EHR_SYSTEM_LEVEL_CODE) AS _Key,
        REPLACE(a.BUDGET_FILE, '.parquet', '') as Budget_File,
        dl.is_pediatrics,
        case
            when len(a.planning_system_level_code) = 4
                and dl.is_advanced_behavior_analysis = FALSE 
                and dl.is_early_intervention = FALSE
                and dl.Raintree_Name not ilike '% School%'
                and dl.Raintree_Name not ilike '% Pool%'
            then True
            else False
        end as is_operational_excellence,
        case
            when len(a.planning_system_level_code) = 4
                and (dl.is_advanced_behavior_analysis = TRUE 
                    or dl.is_early_intervention = TRUE)
                and dl.Raintree_Name not ilike '% School%'
                and dl.Raintree_Name not ilike '% Pool%'
            then True
            else False
        end as is_aba_ei_excellence
    from {{ ref('planning_system_budget') }} as a
    LEFT JOIN {{ ref('org_location_crosswalk') }}  as dl 
        ON a.EHR_SYSTEM_LEVEL_CODE = dl.rt_loc_id
),

daily_budget_adjust_peds as (
    select 
        v.column1 as weekday_of_holiday,
        parse_json(v.column2) as weekday_spread_pct
    from values 
            (1, '{"1": 0.00, "2": 0.29, "3": 0.29, "4": 0.28, "5": 0.14}'),     
            (2, '{"1": 0.33, "2": 0.00, "3": 0.33, "4": 0.27, "5": 0.07}'),
            (3, '{"1": 0.33, "2": 0.33, "3": 0.00, "4": 0.27, "5": 0.07}'),
            (4, '{"1": 0.33, "2": 0.33, "3": 0.27, "4": 0.00, "5": 0.07}'),
            (5, '{"1": 0.25, "2": 0.25, "3": 0.25, "4": 0.25, "5": 0.00}'),
            (-1, '{"1": 0.21, "2": 0.24, "3": 0.23, "4": 0.21, "5": 0.11}')
    as v
),

pivot_unit_budget as (
    select 
        RT_Location_Code,
        Adaptive_Level_Code,
        Adaptive_Level_Name,
        _DATE,
        MAX(visit_budget) as visit_budget,
        MAX(New_Patient_Budget) as New_Patient_Budget,
        MAX(unit_budget) AS unit_budget,
        MAX(unit_or_visit_budget) AS unit_or_visit_budget,
        MAX(unit_of_measure) AS unit_of_measure,
        Business_Days_in_Week,
        Business_Days_in_Month,
         _Key,
        Budget_File,
        IS_PEDIATRICS,
        is_operational_excellence,
        is_aba_ei_excellence
    FROM source
    GROUP BY RT_Location_Code,
        Adaptive_Level_Code,
        Adaptive_Level_Name,
        _DATE,
        Business_Days_in_Week,
        Business_Days_in_Month,
        _Key,
        Budget_File,
        IS_PEDIATRICS,
        is_operational_excellence,
        is_aba_ei_excellence
),

adds_holiday_day as (
    select 
        p.RT_Location_Code,
        p.Adaptive_Level_Code,
        p.Adaptive_Level_Name,
        p._DATE,
        p.visit_budget,
        p.New_Patient_Budget,
        p.unit_budget,
        p.unit_or_visit_budget,
        p.unit_of_measure,
        p.Business_Days_in_Week,
        p.Business_Days_in_Month,
        p._Key,
        p.Budget_File,
        p.is_pediatrics,
        p.is_operational_excellence,
        p.is_aba_ei_excellence,
        extract('dayofweek', p._date) as weekday_num,
        --find the weekday that has no unit or visit budget to map at peds locations to the holiday spread table.
        case
            when p.IS_PEDIATRICS
                and p.business_days_in_week = 4
                and weekday_num between 1 and 5
            then first_value(extract('dayofweek', p._date)) over (
                partition by p.rt_location_code, date_trunc('week', p._date), p.unit_of_measure
                order by case 
                    when weekday_num between 1 and 5
                        and p.unit_or_visit_budget = 0.0 
                        and p.unit_of_measure is not null
                    then 1 else null end
                )
            when p.IS_PEDIATRICS
                and p.business_days_in_week = 5
                and weekday_num between 1 and 5
            then -1
            else null 
        end as weekday_of_holiday
    from pivot_unit_budget as p
),

final as (
select 
    p.RT_Location_Code,
    p.Adaptive_Level_Code,
    p.Adaptive_Level_Name,
    p._DATE,
    datediff('week', date_trunc('week', current_date),    date_trunc('week', p._date)) as _week_offset,
    p.visit_budget,
    coalesce(
        p.visit_budget * p.Business_Days_in_Week * get(c.weekday_spread_pct, to_variant(p.weekday_num)),
        p.visit_budget
    ) as visit_budget_adjusted,
    p.New_Patient_Budget,
    coalesce(
        p.New_Patient_Budget * p.Business_Days_in_Week * get(c.weekday_spread_pct, to_variant(p.weekday_num)),
        p.New_Patient_Budget
    ) as New_Patient_budget_adjusted,
    p.unit_budget,
    coalesce(
        p.unit_budget * p.Business_Days_in_Week * get(c.weekday_spread_pct, to_variant(p.weekday_num)),
        p.unit_budget
    ) as unit_budget_adjusted,
    p.unit_or_visit_budget,
    coalesce(
        p.unit_or_visit_budget * p.Business_Days_in_Week * get(c.weekday_spread_pct, to_variant(p.weekday_num)),
        p.unit_or_visit_budget
    ) as unit_or_visit_budget_adjusted,
    p.unit_of_measure,
    p.Business_Days_in_Week,
    p.Business_Days_in_Month,
    p._Key,
    p.Budget_File,
    p.is_operational_excellence,
    p.is_aba_ei_excellence
from adds_holiday_day as p
left join daily_budget_adjust_peds as c
    on p.weekday_of_holiday = c.weekday_of_holiday
)

select 
    p.RT_Location_Code,
    p.Adaptive_Level_Code,
    p.Adaptive_Level_Name,
    p._DATE,
    p.visit_budget,
    p.visit_budget_adjusted,
    case
        when p._week_offset > 0
        then p.visit_budget_adjusted
        else p.visit_budget
    end as Standard_And_Adjusted_Visit_Budget,
    p.New_Patient_Budget,
    p.New_Patient_Budget_Adjusted,
    case
        when p._week_offset > 0
        then p.New_Patient_Budget_adjusted
        else p.New_Patient_Budget
    end as Standard_And_Adjusted_New_Patient_Budget,
    p.unit_budget,
    p.unit_budget_adjusted,
    case
        when p._week_offset > 0
        then p.unit_budget_adjusted
        else p.unit_budget
    end as Standard_And_Adjusted_Unit_Budget,
    p.unit_or_visit_budget,
    p.unit_or_visit_budget_adjusted,
    case
        when p._week_offset > 0
        then p.unit_or_visit_budget_adjusted
        else p.unit_or_visit_budget
    end as Standard_And_Adjusted_unit_or_visit_Budget,
    p.unit_of_measure,
    p.Business_Days_in_Week,
    p.Business_Days_in_Month,
    p._Key,
    case
        when p._Key is null 
        then p._date || 'Null Key / Not in RT'
        else p._Key
    end as _Key2,
    p.Budget_File,
    p.is_operational_excellence,
    p.is_aba_ei_excellence
from final  as p
