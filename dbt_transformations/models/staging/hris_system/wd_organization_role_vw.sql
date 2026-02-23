{{ config(alias='WD_ORGANIZATION_ROLE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION_ROLE')}}
)

SELECT * FROM stage_data
