{{ config(alias='WD_JOB_PROFILE_COMPENSATION_GRADE_PROFILE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_COMPENSATION_GRADE_PROFILE')}}
)

SELECT * FROM stage_data
