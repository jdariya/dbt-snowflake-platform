{{ config(alias='OUTCOMES_SYSTEM_CHOICE') }}

WITH transform_data AS (
    SELECT  
        QID,
        ID,
        TXT,
        SUBTEXT,
        INQMASKID,
        ENABLED,
        SCORE,
        PROVIDEDID,
        ISEXCLUSIVE
    FROM
    {{ ref('choice_vw') }}
)

SELECT * FROM transform_data
