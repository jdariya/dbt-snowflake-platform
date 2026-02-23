{{ config(alias='WD_PERSON_NAME') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_NAME')}}
)

SELECT * FROM stage_data
