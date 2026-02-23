{{ config(alias='WD_HRIS_SYSTEM__ORGANIZATION_OVERVIEW') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM_HRIS_SYSTEM', 'HRIS_SYSTEM__ORGANIZATION_OVERVIEW')}}
)

SELECT * FROM stage_data
