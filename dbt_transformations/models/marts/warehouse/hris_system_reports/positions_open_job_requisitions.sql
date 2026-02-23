{{ config(alias='POSITIONS_OPEN_JOB_REQUISITIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('positions_open_job_requisitions_vw') }}
)

SELECT * FROM stage_data
