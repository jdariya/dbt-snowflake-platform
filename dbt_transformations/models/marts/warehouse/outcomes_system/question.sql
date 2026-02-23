{{ config(alias='OUTCOMES_SYSTEM_QUESTION') }}

WITH transform_data AS (
    SELECT  
        ID,
        NAME,
        TXT,
        INTRO,
        HEADING,
        INPUTTYPE,
        INPUTVALID,
        REQUIRED,
        ENABLED,
        REPORTTXT,
        MAX,
        PAPERREQUIRED,
        PROVIDEDID,
        ICONFILENAME
    FROM
    {{ ref('question_vw') }}
)

SELECT * FROM transform_data
