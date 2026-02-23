{{ config(alias='WD_PERSON_CONTACT_EMAIL_ADDRESS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_CONTACT_EMAIL_ADDRESS')}}
)

SELECT * FROM stage_data
