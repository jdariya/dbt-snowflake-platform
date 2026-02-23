{{ config(alias='OUTCOMES_SYSTEM_SURVEY_METRIC') }}

WITH transform_data AS (
    SELECT  
        ID,
        SURVEYID,
        QUESTIONID,
        MEASURE,
        SCOREAT1,
        SCOREATN,
        SCOREATE,
        STANDARDERROR,
        SCOREATNPLUS1,
        NUMBEROFRESPONSES,
        CHANGE,
        QUALITY,
        BALLOTID,
        ADJUSTEDMEASURE,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('survey_metric_vw') }}
)

SELECT * FROM transform_data
