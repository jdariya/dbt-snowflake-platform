{{ config(alias='WD_PERSON_CONTACT_EMAIL_ADDRESS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_person_contact_email_address_vw') }}
)

SELECT 
    *
FROM
    stage_data
