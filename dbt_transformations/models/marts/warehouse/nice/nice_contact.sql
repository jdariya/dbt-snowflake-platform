{{ config(alias='NICE_CONTACT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_contact_vw') }}
)

SELECT 
    *
FROM
    stage_data
