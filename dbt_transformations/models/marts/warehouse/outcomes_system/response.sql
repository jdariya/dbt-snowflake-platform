{{ config(alias='OUTCOMES_SYSTEM_RESPONSE') }}

WITH transform_data AS (
    SELECT  
        SURVEYID,
        QUESTIONID,
        TIMEANSWERED,
        ANSWER,
        INHERITED,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('response_vw') }}
)

SELECT * FROM transform_data
