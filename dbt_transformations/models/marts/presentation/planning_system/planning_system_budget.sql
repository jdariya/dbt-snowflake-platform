{{ config(alias='PLANNING_SYSTEM_BUDGET') }}

WITH new_patient_budget AS (
    SELECT
        BUDGET_FILE,
        _DATE,
        ACCOUNT_NAME,
        ACCOUNT_CODE,
        PLANNING_SYSTEM_LEVEL_CODE,
        LEVEL_NAME,
        EHR_SYSTEM_LEVEL_CODE,
        BUDGET_VALUE,
        DAILY_BUDGET,
        null as UNIT_VALUE,
	    null as DAILY_UNITS,
        ADJUSTED_BUSINESS_DAYS,
        PERIOD_START_DATE,
        BUDGET_PERIOD
    FROM {{ ref('new_patient_budget') }}
), 

visit_budget AS (
    SELECT
        BUDGET_FILE,
        _DATE,
        ACCOUNT_NAME,
        ACCOUNT_CODE,
        PLANNING_SYSTEM_LEVEL_CODE,
        LEVEL_NAME,
        EHR_SYSTEM_LEVEL_CODE,
        BUDGET_VALUE,
        DAILY_BUDGET,
        null as UNIT_VALUE,
	    null as DAILY_UNITS,
        ADJUSTED_BUSINESS_DAYS,
        PERIOD_START_DATE,
        BUDGET_PERIOD
    FROM {{ ref('visit_budget') }}
), 

unit_budget AS (
    SELECT
        BUDGET_FILE,
        _DATE,
        ACCOUNT_NAME,
        ACCOUNT_CODE,
        PLANNING_SYSTEM_LEVEL_CODE,
        LEVEL_NAME,
        EHR_SYSTEM_LEVEL_CODE,
        null as BUDGET_VALUE,
        null as DAILY_BUDGET,
        UNIT_VALUE,
	    DAILY_UNITS,
        ADJUSTED_BUSINESS_DAYS,
        PERIOD_START_DATE,
        BUDGET_PERIOD
    FROM {{ ref('unit_budget') }}
)

SELECT *
FROM new_patient_budget

UNION ALL

SELECT *
FROM visit_budget

UNION ALL

SELECT *
from unit_budget
