{{ config(alias='WD_JOB_FAMILY_JOB_FAMILY_GROUP') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_FAMILY_JOB_FAMILY_GROUP')}}
)

SELECT * FROM stage_data
