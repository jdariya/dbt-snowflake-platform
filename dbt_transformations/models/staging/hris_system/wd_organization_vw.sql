{{ config(alias='WD_ORGANIZATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ORGANIZATION')}}
)

SELECT * FROM stage_data
