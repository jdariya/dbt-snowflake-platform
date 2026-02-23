{{ config(alias='WD_POSITION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'POSITION')}}
)

SELECT * FROM stage_data
