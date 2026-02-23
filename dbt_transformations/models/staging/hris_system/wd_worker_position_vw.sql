{{ config(alias='WD_WORKER_POSITION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION')}}
)

SELECT * FROM stage_data
