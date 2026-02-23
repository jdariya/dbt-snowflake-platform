{{ config(alias='NEW_PATIENT_BUDGET') }}
WITH stage_data AS (
    SELECT 
    Budget_File,
    "ACCOUNT NAME" as  Account_Name,
	"ACCOUNT CODE" as Account_Code,
	"LEVEL NAME" as Level_Code,
    CAST(SUBSTRING(_Date, 1, 2) AS INTEGER) AS Month,
    CAST(RIGHT(_Date, 4) AS INTEGER) AS Year,
	Budget_Value
    FROM
    {{source('PLANNING_SYSTEM', "PLANNING_SYSTEM_BUDGET")}}
    where "ACCOUNT NAME" = 'Total NP'
    AND Budget_File LIKE 'planning_system_budget_%.parquet'
)

SELECT * FROM stage_data