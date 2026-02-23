{{ config(alias='ACTUALS_BUDGET') }}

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
    WHERE 
        Budget_File IN ('actuals_budget_2022.parquet', 'actuals_budget_2023.parquet', 'actuals_budget_2024.parquet')
)

SELECT 
    *
FROM 
    stage_data