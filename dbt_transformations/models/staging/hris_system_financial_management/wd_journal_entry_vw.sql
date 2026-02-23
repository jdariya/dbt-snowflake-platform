{{ config(alias='WD_JOURNAL_ENTRY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_FINANCIAL_MANAGEMENT', 'JOURNAL_ENTRY')}}
)

SELECT * FROM stage_data
