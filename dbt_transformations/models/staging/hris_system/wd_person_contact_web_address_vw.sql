{{ config(alias='WD_PERSON_CONTACT_WEB_ADDRESS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'PERSON_CONTACT_WEB_ADDRESS')}}
)

SELECT * FROM stage_data
