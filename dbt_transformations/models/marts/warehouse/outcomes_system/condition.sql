{{ config(alias='OUTCOMES_SYSTEM_CONDITION') }}

WITH transform_data AS (
    SELECT  
        ID,
        NAME,
        TYPE,
        ISPOSTSURGICAL,
        DESCRIPTION,
        BODYREGION,
        UPDATEDID,
        HASPFR
    FROM
    {{ ref('condition_vw') }}
)

SELECT * FROM transform_data
