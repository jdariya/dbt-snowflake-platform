{{
    config(alias='INCOME_STATEMENT_DETAILS_CLINIC')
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
        lever_map map ON ic.LEVEL_CODE = map.LEVEL_CODE
    WHERE 
        ic.LEVEL_CODE != 'Top Level (Rollup)' 
        AND REGEXP_LIKE(ic.ACCOUNT_CODE, '^[0-9]+$') 
        AND NOT REGEXP_LIKE(ic.LEVEL_CODE, '.*Rollup.*','i') 
)

SELECT 
    ACCOUNT_NAME,
    ACCOUNT_CODE,
    LEVEL_NAME,
    LEVEL_CODE,
    REPORTING_MONTH,
    AMOUNT,
    PLANNING_SYSTEM_FILE,
    CASE 
        WHEN PLANNING_SYSTEM_FILE LIKE 'actual%' THEN 'Actual'
        ELSE 'Income' 
    END AS RECORD_TYPE
FROM 
    clinic_data
