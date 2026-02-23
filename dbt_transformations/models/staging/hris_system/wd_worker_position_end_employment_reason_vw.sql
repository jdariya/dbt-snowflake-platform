{{ config(alias='WD_WORKER_POSITION_END_EMPLOYMENT_REASON') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_END_EMPLOYMENT_REASON')}}
)

SELECT * FROM stage_data
