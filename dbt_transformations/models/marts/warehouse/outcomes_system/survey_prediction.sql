{{ config(alias='OUTCOMES_SYSTEM_SURVEY_PREDICTION') }}

WITH transform_data AS (
    SELECT  
        SURVEYID,
        MEASURE,
        SCORE,
        INTAKECHANGE,
        VISITS,
        DURATION,
        SATISFY,
        IPFAVERAGETOTAL,
        NETREVENUE,
        CMSCHANGE,
        COMPLEXITYLEVEL,
        RISKADJUSTMENTFACTORS,
        CROSSWALKQUESTIONAIREID,
        CROSSSCOREBALLOTID,
        AVERAGECHANGEADJUSTMENT,
        AVERAGECHANGE,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('survey_prediction_vw') }}
)

SELECT * FROM transform_data
