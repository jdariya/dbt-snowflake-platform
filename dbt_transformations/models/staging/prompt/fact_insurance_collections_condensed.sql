{{ config(alias='FACT_INSURANCE_COLLECTIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'FACT_INSURANCE_COLLECTIONS')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'FACT_INSURANCE_COLLECTIONS')}}
    )
)

SELECT * FROM stage_data
