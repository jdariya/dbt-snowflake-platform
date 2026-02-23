{{ config(
  alias = 'INCOME_STATEMENT_DETAILS_CLINIC'
) }} WITH gl_data AS (
  SELECT 
    'Revenue' AS FINANCIAL_ITEM, 
    'Patient Revenue' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '410%' 
  UNION ALL 
  SELECT 
    'Revenue' AS FINANCIAL_ITEM, 
    'Management Revenue' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '420%' 
    OR ACCOUNT_CODE LIKE '440%' 
  UNION ALL 
  SELECT 
    'Revenue' AS FINANCIAL_ITEM, 
    'Other Revenue' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '4802%' 
    OR (
      ACCOUNT_CODE LIKE '4803%' 
      AND ACCOUNT_CODE = '48035'
    ) 
    OR ACCOUNT_CODE LIKE '460%' 
    OR ACCOUNT_CODE LIKE '450%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    (
      ACCOUNT_CODE LIKE '610%' 
      AND ACCOUNT_CODE NOT LIKE '6104%' 
      AND ACCOUNT_CODE NOT LIKE '6105%' 
      AND ACCOUNT_CODE != '61032'
    ) 
    OR ACCOUNT_CODE = '61040' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Bonus' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    To_Number(ACCOUNT_CODE) BETWEEN 61045 
    and 61051 
    OR ACCOUNT_CODE = '61032' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'T&B' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '630%' 
    OR ACCOUNT_CODE LIKE '620%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Other Payroll' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    To_Number(ACCOUNT_CODE) BETWEEN 61041 
    and 61044 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Marketing & Advertising' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '660%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Occupancy' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '680%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Professional' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '670%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Travel' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '640%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense-Bank + Other Fees' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE in ('66105', '66190', '66195') 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense-Insurance' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '650%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense-Office & Supplies' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '661%' 
    AND ACCOUNT_CODE NOT IN (
      '66153', '66154', '66155', '66156', 
      '66105', '66190', '66195', '66140', 
      '66142'
    ) 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense - Other' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '681%' 
    OR ACCOUNT_CODE LIKE '699%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'IT' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN (
      '66153', '66154', '66155', '66156'
    ) 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Allocations' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '669%' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'CBO' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('66140') 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'COH' AS MAIN_CATEGORY, 
    '' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('66142') 
  UNION ALL 
  SELECT 
    'Non-Operating Income' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Gain/Loss on Equipment Disposal' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = '48000' 
  UNION ALL 
  SELECT 
    'Non-Operating Income' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Gain/Loss on Sale of Assets' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '4801%' 
  UNION ALL 
  SELECT 
    'Non-Operating Income' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'HHS Stimulus Fund' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = '48035' 
  UNION ALL 
  SELECT 
    'Non-Operating Income' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Interest Income' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '470%' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Depreciation & Amortization' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '666%' 
    AND ACCOUNT_CODE <> '66610' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Income Taxes' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE LIKE '800%' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Interest Expense' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('66610') 
    OR ACCOUNT_CODE LIKE '720%' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Minority Interest' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('74000') 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
    'Non-Recurring Restructuring Expense' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_details_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('89998', '89999')
) 
SELECT 
  *, 
  DATE_TRUNC(
    'MONTH', 
    TO_DATE(REPORTING_MONTH, 'MM/YYYY')
  ) AS REPORTING_MONTH_START_DATE 
FROM 
  gl_data 
ORDER BY 
  LEVEL_CODE, 
  ACCOUNT_CODE, 
  REPORTING_MONTH
