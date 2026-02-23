{{ config(alias='WD_PERSONAL_INFORMATION_ETHNICITY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSONAL_INFORMATION_ETHNICITY')}}
)

SELECT * FROM stage_data
