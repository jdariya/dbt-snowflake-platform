{{ config(alias='WD_ORGANIZATION_LEADER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION_LEADER')}}
)

SELECT * FROM stage_data
