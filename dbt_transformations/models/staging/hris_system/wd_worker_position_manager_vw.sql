{{ config(alias='WD_WORKER_POSITION_MANAGER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_MANAGER')}}
)

SELECT * FROM stage_data
