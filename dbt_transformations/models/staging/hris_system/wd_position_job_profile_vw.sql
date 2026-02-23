{{ config(alias='WD_POSITION_JOB_PROFILE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION_JOB_PROFILE')}}
)

SELECT * FROM stage_data
