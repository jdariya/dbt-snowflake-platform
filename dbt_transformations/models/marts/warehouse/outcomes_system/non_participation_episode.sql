{{ config(alias='OUTCOMES_SYSTEM_NON_PARTICIPATION_EPISODE') }}

WITH transform_data AS (
    SELECT  
        ID,
        EPISODEID,
        NONPARTICIPATIONID,
        EXPLANATION,
        ACTIVE,
        EVALUATIONDATE,
        CREATIONTIME,
        LASTMODIFIED,
        SITEID,
        ORGANIZATIONID,
        PRACID
    FROM
    {{ ref('non_participation_episode_vw') }}
)

SELECT * FROM transform_data
