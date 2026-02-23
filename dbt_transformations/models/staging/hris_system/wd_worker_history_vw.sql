{{ config(alias='WD_WORKER_HISTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_HISTORY')}}
)

SELECT * FROM stage_data
