{{ config(alias='WD_ORGANIZATION_HIERARCHY_DETAIL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION_HIERARCHY_DETAIL')}}
)

SELECT * FROM stage_data
