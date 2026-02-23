{{ config(alias='OUTCOMES_SYSTEM_NON_PARTICIPATION_REASON') }}

WITH transform_data AS (
    SELECT  
        ID,
        TYPE,
        REASON,
        DESCRIPTION,
        SORT,
        VALID,
        ENABLED,
        RETIRED,
        CREATIONTIME,
        LASTMODIFIED,
        OLDID
    FROM
    {{ ref('non_participation_reason_vw') }}
)

SELECT * FROM transform_data
