{{ config(alias='WD_PERSON_IDENTITY_DOCUMENT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_IDENTITY_DOCUMENT')}}
)

SELECT * FROM stage_data
