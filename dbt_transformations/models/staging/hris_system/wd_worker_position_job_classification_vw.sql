{{ config(alias='WD_WORKER_POSITION_JOB_CLASSIFICATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_JOB_CLASSIFICATION')}}
)

SELECT * FROM stage_data
