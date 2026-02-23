{{ config(alias='WD_WORKER_POSITION_ORGANIZATION_HISTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_POSITION_ORGANIZATION_HISTORY')}}
)

SELECT * FROM stage_data
