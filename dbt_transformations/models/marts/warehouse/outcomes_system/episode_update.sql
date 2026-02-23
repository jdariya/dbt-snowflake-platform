{{ config(alias='OUTCOMES_SYSTEM_EPISODE_UPDATE') }}

WITH transform_data AS (
    SELECT  
        ID,
        EPISODEID,
        CONTEXT,
        SURGERY,
        ACUITY,
        PRESCRIPTION,
        EXERCISE,
        TREATMENT,
        VISIT,
        FEARMEASURE,
        CREATIONTIME,
        ENDTIME,
        STARTTIME,
        ISPAPER,
        REID,
        ACTUALENDTIME,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('episode_update_vw') }}
)

SELECT * FROM transform_data
