{{
    config(alias='INCOME_STATEMENT_TOTAL_CLINIC')
}}

WITH lever_map AS ( 
    SELECT DISTINCT 
        LEVEL_CODE, 
        LEVEL_NAME
    FROM 
        {{ ref('level_map_vw') }}
),

clinic_data AS (
    SELECT 
        ic.ACCOUNT_NAME,
        ic.ACCOUNT_CODE,
        map.LEVEL_NAME,
        ic.LEVEL_CODE,
        ic.REPORTING_MONTH,
        ic.AMOUNT,
        ic.PLANNING_SYSTEM_FILE  
    FROM 
        {{ ref('income_statement_vw') }} ic 
    LEFT JOIN 
        lever_map map ON map.LEVEL_CODE = TRIM(REPLACE(ic.LEVEL_CODE, '(Rollup)', ''))
    WHERE 
        ic.LEVEL_CODE != 'Top Level (Rollup)' 
        AND REGEXP_LIKE(ic.LEVEL_CODE, '.*Rollup.*','i')
)

SELECT 
    *,
    CASE 
        WHEN PLANNING_SYSTEM_FILE LIKE 'actual%' THEN 'Actual'
        ELSE 'Income' 
    END AS RECORD_TYPE
FROM 
    clinic_data
