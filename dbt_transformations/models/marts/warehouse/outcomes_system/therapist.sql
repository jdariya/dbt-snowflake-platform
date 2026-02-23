{{ config(alias='OUTCOMES_SYSTEM_THERAPIST') }}

WITH transform_data AS (
    SELECT  
        ID,
        ORGANIZATIONID,
        FIRSTNAME,
        LASTNAME,
        ALIAS,
        NPI,
        CPAMEMBERID,
        EMAIL,
        QUALIFICATIONS,
        CREDENTIALS,
        ENABLED,
        EXTERNALID,
        CREATEDTIME,
        RECEIVEPATIENTREPORTALERTS,
        REID,
        ACCESSLEVEL
    FROM
    {{ ref('therapist_vw') }}
)

SELECT * FROM transform_data
