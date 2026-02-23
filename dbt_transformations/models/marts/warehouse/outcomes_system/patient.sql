{{ config(alias='OUTCOMES_SYSTEM_PATIENT') }}

WITH transform_data AS (
    SELECT  
        ID,
        ORGANIZATIONID,
        EMAIL,
        FIRSTNAME,
        LASTNAME,
        DATEOFBIRTH,
        GENDER,
        LANGUAGE,
        LASTMODIFIED,
        LASTMODIFIEDBY,
        LASTMODIFIEDBYIP,
        ALIAS,
        DEFAULTSITEID,
        EXTERNALID,
        ENABLED,
        MIDDLEINITIAL,
        REID
    FROM
    {{ ref('patient_vw') }}
)

SELECT * FROM transform_data
