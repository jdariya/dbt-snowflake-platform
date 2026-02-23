{{ config(alias='WD_PERSON_CONTACT_PHONE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_person_contact_phone_vw') }}
)

SELECT 
    *
FROM
    stage_data
