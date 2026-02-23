{{ config(alias='POSITIONS_OPEN_JOB_REQUISITIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'POSITIONS_OPEN_JOB_REQUISITIONS') }}
)

SELECT * FROM stage_data
