{{ config(alias='planning_system_weekly_budgets') }}

WITH stage_data AS (
    SELECT 
    "PLANNING_SYSTEM_FILE" as PLANNING_SYSTEM_FILE,
	"ACCOUNT NAME" as  Account_Name,
	"ACCOUNT CODE" as Account_Code,
	"LEVEL NAME" as Level_Code,
	WEEKS,
	VARIABLE,
	AMOUNT,
	TO_DATE(DATEs, 'DD-MM-YYYY') AS DATES
    FROM
    {{source('PLANNING_SYSTEM', "PLANNING_SYSTEM_WEEKLY_BUDGETS_DATA_2025")}}
)

SELECT 
    *
FROM 
    stage_data

    