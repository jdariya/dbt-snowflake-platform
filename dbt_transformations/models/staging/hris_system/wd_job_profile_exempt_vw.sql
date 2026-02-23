{{ config(alias='WD_JOB_PROFILE_EXEMPT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_EXEMPT')}}
)

SELECT * FROM stage_data
