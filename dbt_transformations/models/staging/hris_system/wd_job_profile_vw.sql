{{ config(alias='WD_JOB_PROFILE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE')}}
)

SELECT * FROM stage_data
