{{ config(alias='WD_WORKER_EVENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_EVENT')}}
)

SELECT * FROM stage_data
