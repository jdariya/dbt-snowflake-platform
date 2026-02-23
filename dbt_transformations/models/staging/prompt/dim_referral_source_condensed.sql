{{ config(alias='DIM_REFERRAL_SOURCE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('PROMPT_S3', 'DIM_REFERRAL_SOURCE')}}
    WHERE table_run_timestamp::date = (
        SELECT MAX(table_run_timestamp::date)
        FROM {{source('PROMPT_S3', 'DIM_REFERRAL_SOURCE')}}
    )
)

SELECT * FROM stage_data