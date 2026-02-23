{{ config(
  alias = 'INCOME_STATEMENT_TOTAL_CLINIC'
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Patient_Rev' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Mgmt_Rev' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Other_Rev' 
  UNION ALL 
  SELECT 
    'Revenue' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Revenue' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - PT Aides' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_PT_Aides' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - Director' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_Director' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - PC/PR' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_PC_PR' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - Trainers' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_Trainers' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - ARPC/RPC' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_ARPC_RPC' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - Clinical Staff' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_Clinical_Staff' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - Executive' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_Executive' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
    'Salary Expense - Driver' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Salary_Expense_Driver' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Bonus' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'T_and_B' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Other_Payroll' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'Payroll' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Payroll' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Marketing_Advertising' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Occupancy' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Professional' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Professional Fees' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Professional_Fees' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Travel' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Bank_Other_Fees' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense - Insurance' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Insurance' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
    'Other Expense' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Other_Expense' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Office_and_Supplies' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Other_Expense2' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'IT' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    'OpEx' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'OpEx' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Allocations' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'CBO' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'COH' 
  UNION ALL 
  SELECT 
    'Expenses' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Expenses' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Gain_Equip_Disposal' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Gain_Sale_of_Assets' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'HHS_Stimulus_Fund' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Interest_Income' 
  UNION ALL 
  SELECT 
    'Non_Operating_Income' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Below_the_Line_Rev' 
  UNION ALL 
  SELECT 
    'Non_Operating_Income' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Non_Operating_Income' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Depr_and_Amort_BTL' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Loss_Sale_of_Assets' 
  UNION ALL 
  SELECT 
    'Non-Operating Income' AS FINANCIAL_ITEM, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Income_Taxes' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Interest_Expense_BTL' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Minority_Interest' 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'NR_Restruct_Expense' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    'Below the Line' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Below_the_Line_Exp' 
  UNION ALL 
  SELECT 
    'Non-Operating Expense' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Non_Operating_Expense' 
  UNION ALL 
  SELECT 
    'Net Income' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Net_Income' 
  UNION ALL 
  SELECT 
    'Net Income%' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'm_Net_Income_Pct' 
  UNION ALL 
  SELECT 
    'EBITDA' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'm_EBITDA' 
  UNION ALL 
  SELECT 
    'EBITDA%' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'm_EBITDA_Pct' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'CBO AddBacks' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE IN ('CBO_Addbacks', 'CBOAddbacks') 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'Corporate Addback - Payroll' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Corp_Addback_Payroll' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'orporate Addback - OpEx' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Corp_Addback_OpEx' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'Total Corporate Addbacks' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Corp_Addbacks' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'Corporate Addback - OpEx (Test)' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Corp_Addback_Opex_Test' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'De Novo Start-Up Losses' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'DeNovo_Losses' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'Lendor De Novo Maturity Credit' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Lendor_De_Novo_Maturity_Credit' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'Investor De Novo Maturity Credit' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Investor_De_Novo_Maturity_Credit' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    'M&A Annualization Credit' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'MA_Annualization_Credit' 
  UNION ALL 
  SELECT 
    'Addbacks' AS FINANCIAL_ITEM, 
    '' AS MAIN_CATEGORY, 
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
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'PL_Addbacks' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Total Visits' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Total_Visits' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Budgeted Visits' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Budgeted_Visits' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Total NP' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Total_NP' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Budgeted NP' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Budgeted_NP' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Total Units' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Total_Units' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Budgeted Units' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Budgeted_Units' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Non Raintree Visits' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Non_RainTree_Visits' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Non RainTree NP' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Non_RainTree_NP' 
  UNION ALL 
  SELECT 
    'Per Visit Metrics' AS FINANCIAL_ITEM, 
    'Visits & Units' AS MAIN_CATEGORY, 
    'Non RainTree Units' AS CATEGORY, 
    ACCOUNT_NAME AS DETAIL_CATEGORY, 
    ACCOUNT_CODE, 
    LEVEL_CODE, 
    LEVEL_NAME, 
    REPORTING_MONTH, 
    AMOUNT, 
    RECORD_TYPE 
  FROM 
    {{ ref(
      'income_statement_total_clinic'
    ) }} 
  WHERE 
    ACCOUNT_CODE = 'Non_RainTree_Units'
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
