{{ config(alias='WD_JOB_FAMILY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_FAMILY')}}
)

SELECT * FROM stage_data
