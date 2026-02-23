{{ config(alias='WD_MILITARY_SERVICE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'MILITARY_SERVICE')}}
)

SELECT * FROM stage_data
