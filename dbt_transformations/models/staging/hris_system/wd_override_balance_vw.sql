{{ config(alias='WD_OVERRIDE_BALANCE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'OVERRIDE_BALANCE')}}
)

SELECT * FROM stage_data
