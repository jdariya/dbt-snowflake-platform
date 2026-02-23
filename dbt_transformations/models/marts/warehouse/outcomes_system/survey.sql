{{ config(alias='OUTCOMES_SYSTEM_SURVEY') }}

WITH transform_data AS (
    SELECT  
        ID,
        EPISODEID,
        EPISODEUPDATEID,
        CREATIONTIME,
        STARTTIME,
        ENDTIME,
        BALLOTID,
        ISPAPER,
        TYPE,
        MEASURE,
        SCORE,
        NOTENOUGHDATA,
        USERDATA,
        CMSLIMITATION,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('survey_vw') }}
)

SELECT * FROM transform_data
