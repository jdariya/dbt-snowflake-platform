{{ config(alias='DC_ICD_10_CODES_VW') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('DIAGNOSIS_CODES', 'ICD_10_CODES_1_SHEET_1')}}
)

SELECT * FROM stage_data