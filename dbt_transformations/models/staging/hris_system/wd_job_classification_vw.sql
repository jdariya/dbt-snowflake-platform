{{ config(alias='WD_JOB_CLASSIFICATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_CLASSIFICATION')}}
)

SELECT * FROM stage_data
