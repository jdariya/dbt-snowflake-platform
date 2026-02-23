{{ config(alias='WDAP_FTE_ENHANCED') }}

WITH wdap_fte_enhanced as (
    SELECT 
    cf_lrv_clinic_id_for_journal_line AS clinic_id,
    cf_ee_sum_of_total_hours_worked AS total_hours_worked,
    cf_lrv_job_family AS job_family,
    cf_sri_total_hours_worked AS total_hours_paid,
    fte.cost_center AS cost_center_name,
    hire_date,
    DATEDIFF(year, TO_DATE(hire_date), current_date()) as tenure,
    CASE 
        WHEN tenure >= 3 THEN '3+ Years'
        ELSE 'New Hires'
    END AS tenure_description,
    job_family AS job_family_specific,
    job_profile,
    location,
    pay_component,
    payroll_period,
    TO_DATE(SPLIT_PART(TRIM(SPLIT_PART(payroll_period, '(', 1)), ' - ', 1), 'MM/DD/YYYY') as payroll_period_start,
    TO_DATE(SPLIT_PART(TRIM(SPLIT_PART(payroll_period, '(', 1)), ' - ', 2), 'MM/DD/YYYY') as payroll_period_end,
    payroll_period LIKE '%(Weekly%' as is_weekly,
    position,
    teammate_id,
    time_type,
    worker,
    job_classification_groups,
    first_day_of_leave,
    last_day_of_leave_actual,
    parentrtlocid,
    org_report_name,
    accounting_code,
    loc.cost_center,
    rt_loc_id,
    ehr_system_name,
    billing_name,
    territory,
    region,
    state,
    planning_system_acquisition_type,
    planning_system_active_cohort_type AS cohort_type,
    planning_system_broad_cohort_type AS broad_cohort_type,
    planning_system_narrow_cohort_type AS narrow_cohort_type,
    planning_system_service_line AS service_line,
    CASE 
        WHEN loc.is_advanced_behavior_analysis = TRUE THEN 'CAP_IRFK_ABA.Final_FTE'
        WHEN loc.is_advanced_behavior_analysis = FALSE AND loc.is_pediatrics = TRUE THEN 'CAP_IRFK_PEDS.FTE_Final'
        WHEN loc.is_pediatrics = FALSE THEN 'CAP_IRPT_Clinic_Staff.FTE_Final'
    END AS budget_account_code
    FROM {{ ref('wdap_fte_to_use') }} fte
    LEFT JOIN 
    (SELECT *
    FROM (
        SELECT *,
            ROW_NUMBER() OVER (
                PARTITION BY org_report_name
                ORDER BY org_report_name
            ) AS rn
        FROM {{ ref('org_location_crosswalk') }}
        where active_status = TRUE AND override_location_code IS NULL) filtered_location
    WHERE rn = 1) loc 
    on fte.cf_lrv_clinic_id_for_journal_line = loc.cost_center 
    where fte._fivetran_deleted = FALSE and fte.pay_component != 'PTO Payout' and fte.pay_component != 'ESL Payout'
),
biweekly_anchors AS (
    SELECT DISTINCT
        payroll_period_start as anchor_start,
        payroll_period_end as anchor_end
    FROM wdap_fte_enhanced
    WHERE is_weekly = FALSE
),
mapped AS (
    SELECT
        w.* EXCLUDE (payroll_period, payroll_period_start, payroll_period_end),
        COALESCE(b.anchor_start, w.payroll_period_start) as payroll_period_start,
        COALESCE(b.anchor_end, w.payroll_period_end) as payroll_period_end
    FROM wdap_fte_enhanced w
    LEFT JOIN biweekly_anchors b
        ON w.payroll_period_start >= b.anchor_start
        AND w.payroll_period_end <= b.anchor_end
        AND w.is_weekly = TRUE
)

SELECT
    m.* EXCLUDE (total_hours_worked, total_hours_paid),
    SUM(total_hours_worked) as total_hours_worked,
    SUM(total_hours_paid) as total_hours_paid,
    TO_CHAR(MIN(payroll_period_start), 'MM/DD/YYYY') || ' - ' ||
    TO_CHAR(MAX(payroll_period_end), 'MM/DD/YYYY') as payroll_period
FROM mapped m
GROUP BY ALL
ORDER BY clinic_id, payroll_period_end
