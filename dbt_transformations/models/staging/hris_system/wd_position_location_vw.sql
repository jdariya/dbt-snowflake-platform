{{ config(alias='WD_POSITION_LOCATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION_LOCATION')}}
)

SELECT * FROM stage_data
