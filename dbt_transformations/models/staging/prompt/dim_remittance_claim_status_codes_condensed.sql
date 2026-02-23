{{ config(alias='DIM_REMITTANCE_CLAIM_STATUS_CODES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_REMITTANCE_CLAIM_STATUS_CODES')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_REMITTANCE_CLAIM_STATUS_CODES')}}
    )
)

SELECT * FROM stage_data
