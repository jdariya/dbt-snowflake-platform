{{ config(alias='WD_ABSENCE_INPUT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ABSENCE_INPUT')}}
)

SELECT * FROM stage_data
