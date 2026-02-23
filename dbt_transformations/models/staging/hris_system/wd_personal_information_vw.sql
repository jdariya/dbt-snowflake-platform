{{ config(alias='WD_PERSONAL_INFORMATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSONAL_INFORMATION')}}
)

SELECT * FROM stage_data
