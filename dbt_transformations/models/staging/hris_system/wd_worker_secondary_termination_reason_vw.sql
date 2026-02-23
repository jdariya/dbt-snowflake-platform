{{ config(alias='WD_WORKER_SECONDARY_TERMINATION_REASON') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER_SECONDARY_TERMINATION_REASON')}}
)

SELECT * FROM stage_data
