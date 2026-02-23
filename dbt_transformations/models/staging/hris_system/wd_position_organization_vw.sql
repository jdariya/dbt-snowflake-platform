{{ config(alias='WD_POSITION_ORGANIZATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION_ORGANIZATION')}}
)

SELECT * FROM stage_data
