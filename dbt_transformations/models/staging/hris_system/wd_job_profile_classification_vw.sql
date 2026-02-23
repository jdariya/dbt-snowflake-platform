{{ config(alias='WD_JOB_PROFILE_CLASSIFICATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_PROFILE_CLASSIFICATION')}}
)

SELECT * FROM stage_data
