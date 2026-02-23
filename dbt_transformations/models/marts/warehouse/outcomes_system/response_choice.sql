{{ config(alias='OUTCOMES_SYSTEM_RESPONSE_CHOICE') }}

WITH transform_data AS (
    SELECT  
        SURVEYID,
        QUESTIONID,
        CHOICEID,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('response_choice_vw') }}
)

SELECT * FROM transform_data
