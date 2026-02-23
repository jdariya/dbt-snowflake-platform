{{ config(alias='WD_JOB_REQUISITION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_REQUISITION')}}
)

SELECT * FROM stage_data
