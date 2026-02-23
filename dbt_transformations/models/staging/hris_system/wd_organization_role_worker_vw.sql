{{ config(alias='WD_ORGANIZATION_ROLE_WORKER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION_ROLE_WORKER')}}
)

SELECT * FROM stage_data
