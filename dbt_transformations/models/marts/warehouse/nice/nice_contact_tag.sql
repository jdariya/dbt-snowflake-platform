{{ config(alias='NICE_CONTACT_TAG') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_contact_tag_vw') }}
)

SELECT 
    *
FROM
    stage_data
