{{ config(alias='WD_PERSONAL_INFORMATION_HISTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSONAL_INFORMATION_HISTORY')}}
)

SELECT * FROM stage_data
