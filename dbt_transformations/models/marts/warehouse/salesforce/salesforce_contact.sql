{{ config(alias='SALESFORCE_CONTACT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('salesforce_contact_vw') }}
)

SELECT 
    *
FROM
    stage_data
