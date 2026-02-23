{{ config(alias='WD_JOB_PROFILE_RESTRICT_TO_COUNTRY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_RESTRICT_TO_COUNTRY')}}
)

SELECT * FROM stage_data
