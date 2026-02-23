{{ config(alias='WD_JOB_REQUISITION_ADDITIONAL_LOCATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_REQUISITION_ADDITIONAL_LOCATION')}}
)

SELECT * FROM stage_data
