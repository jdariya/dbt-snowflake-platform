{{ config(alias='WD_COMPENSATION_MATRIX') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'COMPENSATION_MATRIX')}}
)

SELECT * FROM stage_data
