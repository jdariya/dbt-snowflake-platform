{{ config(alias='WD_WORKER_POSITION_ORGANIZATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_ORGANIZATION')}}
)

SELECT * FROM stage_data
