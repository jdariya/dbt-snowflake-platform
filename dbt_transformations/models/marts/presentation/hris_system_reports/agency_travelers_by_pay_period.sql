{{ config(alias='AGENCY_TRAVELERS_BY_PAY_PERIOD') }}

WITH pay_periods AS (
    SELECT DISTINCT payroll_period_start, payroll_period_end 
    FROM {{ ref('wdap_fte_enhanced') }}
), 

stage_data AS (
    SELECT 
        CONTINGENT_WORKER_ID,
        CONTINGENT_WORKER_PROFILE,
        CONTINGENT_WORKER_TYPE,
        CONTRACT_START_DATE,
        CONTRACT_END_DATE,
        PAYROLL_PERIOD_START,
        PAYROLL_PERIOD_END,
        SCHEDULED_WEEKLY_HOURS * 2 AS SCHEDULED_PAY_PERIOD_HOURS,
        FULL_NAME,
        JOB_PROFILE,
        LEGAL_NAME,
        LOCATION,
        LEFT(LOCATION, 4) AS CLINIC_ID,
        REGION,
        TERRITORY,
        LOCATION_ADDRESS_STATE,
        MANAGER,
        MOBILE_PHONE_NUMBER,
        ORIGINAL_HIRE_DATE,
        PERSONAL_EMAIL,
        COST_CENTER,
        SOURCE,
        WORK_EMAIL
    FROM {{ ref('agency_travelers') }} contractors
    JOIN pay_periods pp on pp.payroll_period_start <= contractors.contract_end_date
    AND pp.payroll_period_end >= contractors.contract_start_date
    ORDER BY contingent_worker_id, contract_start_date
)

SELECT * FROM
stage_data