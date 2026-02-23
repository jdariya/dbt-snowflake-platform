{{ config(alias='WD_JOB_FAMILY_JOB_PROFILE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_FAMILY_JOB_PROFILE')}}
)

SELECT * FROM stage_data
