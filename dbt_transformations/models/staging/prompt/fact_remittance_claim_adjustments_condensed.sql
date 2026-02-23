{{ config(alias='FACT_REMITTANCE_CLAIM_ADJUSTMENTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_REMITTANCE_CLAIM_ADJUSTMENTS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_REMITTANCE_CLAIM_ADJUSTMENTS')}}
    )
)

SELECT * FROM stage_data
