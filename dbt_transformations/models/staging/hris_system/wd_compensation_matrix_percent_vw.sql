{{ config(alias='WD_COMPENSATION_MATRIX_PERCENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'COMPENSATION_MATRIX_PERCENT')}}
)

SELECT * FROM stage_data
