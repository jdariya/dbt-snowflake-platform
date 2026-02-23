{{ config(alias='VISIT_BUDGET_WEEKLY') }}

with source as (
    select *
    from {{source('PLANNING_SYSTEM', 'PLANNING_SYSTEM_WEEKLY')}}
),

stage_data as (
    select distinct
        "PLANNING_SYSTEM_FILE" as Budget_File,
        "ACCOUNT NAME" as  Account_Name,
        "ACCOUNT CODE" as Account_Code,
        "LEVEL NAME" as Level_Code,
        AMOUNT as BUDGET_VALUE,
        coalesce(
            TRY_TO_DATE(WEEKS, 'MM_DD_YYYY'),
            TRY_TO_DATE(WEEKS, 'MM.DD.YYYY')
        ) as week_start_date
    from source
    where Account_Name IN ('Final Visits', 'Visits Final')
        and Budget_File LIKE 'planning_system_weekly_budgets_%.parquet'
)

select *
from stage_data
