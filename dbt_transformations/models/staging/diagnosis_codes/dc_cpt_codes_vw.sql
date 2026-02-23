{{ config(alias='DC_CPT_CODES_VW') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('DIAGNOSIS_CODES', 'CPT_CODES_SHEET_1')}}
)

SELECT * FROM stage_data