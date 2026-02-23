{{ config(alias='WD_JOB_PROFILE_WORKER_COMPENSATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_WORKER_COMPENSATION')}}
)

SELECT * FROM stage_data
