{{ config(alias='WD_JOB_CLASSIFICATION_GROUP') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'JOB_CLASSIFICATION_GROUP')}}
)

SELECT * FROM stage_data
