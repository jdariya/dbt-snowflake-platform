{{ config(alias='WD_PERSON_CONTACT_PHONE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_CONTACT_PHONE')}}
)

SELECT * FROM stage_data
