{{ config(alias='WD_WORKER_POSITION_HISTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_HISTORY')}}
)

SELECT * FROM stage_data
