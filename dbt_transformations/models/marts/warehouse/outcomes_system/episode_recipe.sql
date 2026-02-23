{{ config(alias='OUTCOMES_SYSTEM_EPISODE_RECIPE') }}

WITH transform_data AS (
    SELECT  
        ID,
        ALIAS,
        BODYPARTID,
        IMPAIRMENTID,
        CARETYPEID,
        CREATIONDATE,
        LASTMODIFIED,
        NAME,
        DESCRIPTION,
        ACTIVE
    FROM
    {{ ref('episode_recipe_vw') }}
)

SELECT * FROM transform_data
