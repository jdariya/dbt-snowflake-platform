{{ config(alias='WD_ORGANIZATION_ASSIGNMENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION_ASSIGNMENT')}}
)

SELECT * FROM stage_data
