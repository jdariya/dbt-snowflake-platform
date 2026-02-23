{{ config(alias='WD_JOURNAL_SOURCE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_FINANCIAL_MANAGEMENT', 'JOURNAL_SOURCE')}}
)

SELECT * FROM stage_data
