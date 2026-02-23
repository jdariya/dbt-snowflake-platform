{{ config(alias='WD_POSITION_WORKER_TYPE_RESTRICTION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION_WORKER_TYPE_RESTRICTION')}}
)

SELECT * FROM stage_data
