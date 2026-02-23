{{ config(alias='WD_WORKTAG') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_FINANCIAL_MANAGEMENT', 'WORKTAG')}}
)

SELECT * FROM stage_data
