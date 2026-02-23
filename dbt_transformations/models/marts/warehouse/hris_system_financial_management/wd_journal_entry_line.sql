{{ config(alias='WD_JOURNAL_ENTRY_LINE') }}

WITH stage_data AS (
    SELECT
        ACCOUNT_SET_NAME,
        ALTERNATE_LEDGER_ACCOUNT_ID,
        BUDGET_DATE,
        CREDIT_AMOUNT,
        CURRENCY_ID,
        CURRENCY_RATE,
        DEBIT_AMOUNT,
        EXCLUDE_FROM_SPEND_REPORT,
        EXTERNAL_REFERENCE_ID,
        "INDEX",
        JOURNAL_ENTRY_ID,
        JOURNAL_LINE_NUMBER,
        LEDGER_ACCOUNT_CODE,
        LEDGER_ACCOUNT_ID,
        LEDGER_CREDIT_AMOUNT,
        LEDGER_DEBIT_AMOUNT,
        LINE_COMPANY_ID,
        LINE_ORDER,
        MEMO,
        QUANTITY,
        QUANTITY_2,
        _FIVETRAN_DELETED,
        _FIVETRAN_SYNCED
    FROM
        {{ ref('wd_journal_entry_line_vw') }}
)

SELECT 
    *
FROM
    stage_data
