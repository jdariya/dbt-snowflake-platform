{{
    config(alias='INCOME_STATEMENT_TOTAL_GL')
}}

WITH gl_data AS ( 
    SELECT 
        ic.ACCOUNT_NAME,
        ic.ACCOUNT_CODE,
        ic.LEVEL_CODE,
        ic.REPORTING_MONTH,
        ic.AMOUNT,
        ic.PLANNING_SYSTEM_FILE  
    FROM 
        {{ ref('income_statement_vw') }} ic 
    WHERE 
        ic.LEVEL_CODE = 'Top Level (Rollup)'  
        AND NOT REGEXP_LIKE(ic.ACCOUNT_CODE, '^[0-9]+$')
)

SELECT 
    ACCOUNT_NAME,
    ACCOUNT_CODE,
    LEVEL_CODE,
    REPORTING_MONTH,
    AMOUNT,
    PLANNING_SYSTEM_FILE,
    CASE 
        WHEN PLANNING_SYSTEM_FILE LIKE 'actual%' THEN 'Actual'
        ELSE 'Income' 
    END AS RECORD_TYPE
FROM 
    gl_data
