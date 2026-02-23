{{ config(alias='ACTUALS_BUDGET') }}

WITH stage_data AS (
    SELECT 
    *
    FROM
    {{ ref('actuals_budget_vw') }}
), 

level_map AS (
    SELECT
        Level_Code,
        Level_Name
    FROM
        {{ ref('level_map_vw') }}
    group by 
        Level_Code,
        Level_Name
),

ehr_system_planning_system_codes AS (
    SELECT
        Code,
        Adaptive_Level_Code
    FROM
        {{ref('rt_planning_system_map')}}
),

final_actuals AS (
    SELECT
    sd.Budget_File,
    sd.Account_Name,
	sd.Account_Code,
	sd.Level_Code,
    CASE
        WHEN sd.Level_Code = lm.Level_Code THEN lm.Level_Name 
        ELSE NULL
    END AS Level_Name,
    CASE
        WHEN sd.Level_Code = ra.Adaptive_Level_Code THEN ra.Code
        ELSE NULL
    END AS Raintree_Level_Code,
    sd.Month,
    sd.Year, 
	sd.Budget_Value
    FROM
        stage_data sd
    LEFT JOIN
        level_map lm ON sd.Level_Code = lm.Level_Code
    LEFT JOIN 
        ehr_system_planning_system_codes ra ON sd.Level_Code = ra.Adaptive_Level_Code

)

SELECT * FROM final_actuals