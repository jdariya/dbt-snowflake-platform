{{ config(alias='CLINICAL_FTE_BUDGET_JOB_FAMILY') }}

WITH stage_data AS (
    SELECT 
    CLINICAL_FTE_FILE,
    "ACCOUNT NAME" as  Account_Name,
	"ACCOUNT CODE" as Account_Code,
	"LEVEL NAME" as Level_Code,
    CASE
    WHEN "JOB FAMILY" = 'Job Family' THEN 'Clinicians'
    WHEN "JOB FAMILY" = 'JOB_FAMILY-3-51' THEN NULL
    ELSE "JOB FAMILY"
    END as Job_Family,
    CAST(SUBSTRING(_Date, 1, 2) AS INTEGER) AS Month,
    CAST(RIGHT(_Date, 4) AS INTEGER) AS Year, 
	Amount as CLINICAL_FTE_VALUE
    FROM
    {{source('PLANNING_SYSTEM', "CLINICAL_FTE_BUDGET")}}
)

SELECT 
    *
FROM 
    stage_data