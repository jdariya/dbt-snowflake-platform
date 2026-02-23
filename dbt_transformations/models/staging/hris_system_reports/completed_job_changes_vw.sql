{{ config(alias='COMPLETED_JOB_CHANGES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'COMPLETED_JOB_CHANGES') }}
)

SELECT * FROM stage_data
