{{ config(alias='OUTCOMES_SYSTEM_BALLOT') }}

WITH transform_data AS (
    SELECT  
        ID,
        NAME,
        TYPE,
        FUNCTIONALSTAGEGROUPID,
        ISNAMEID,
        ALGORITHM,
        ALGOXMLSERIAL,
        QGROUPID,
        PAPERQGROUPID,
        ISSUESORT,
        PAPERSORT,
        LICENSE,
        USEOPTIONALSURVEYHANDLER,
        REPORTLABEL,
        SCORETYPE,
        SCOREMAX,
        SCOREMIN,
        MAXISGOOD,
        SCALE,
        LOOKUPTHRESHOLD,
        MEASURENAMEOVERRIDE,
        CATMAX,
        PAPERMAX
    FROM
    {{ ref('ballot_vw') }}
)

SELECT * FROM transform_data
