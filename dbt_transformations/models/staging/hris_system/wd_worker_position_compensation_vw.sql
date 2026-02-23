{{ config(alias='WD_WORKER_POSITION_COMPENSATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_COMPENSATION')}}
)

SELECT * FROM stage_data
