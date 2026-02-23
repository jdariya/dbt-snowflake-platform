{{ config(alias='WD_CALCULATED_TIME_BLOCK') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'CALCULATED_TIME_BLOCK')}}
)

SELECT * FROM stage_data