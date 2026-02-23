{{ config(alias='WD_JOB_PROFILE_PAY_RATE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_PAY_RATE')}}
)

SELECT * FROM stage_data
