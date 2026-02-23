{{ config(alias='WD_WORKER_LEAVE_STATUS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_LEAVE_STATUS')}}
)

SELECT * FROM stage_data
