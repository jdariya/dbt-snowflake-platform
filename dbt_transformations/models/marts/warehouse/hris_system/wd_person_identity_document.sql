{{ config(alias='WD_PERSON_IDENTITY_DOCUMENT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_person_identity_document_vw') }}
)

SELECT 
    *
FROM
    stage_data
