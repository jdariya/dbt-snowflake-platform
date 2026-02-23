{{ config(alias='WD_POSITION_JOB_FAMILY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION_JOB_FAMILY')}}
)

SELECT * FROM stage_data
