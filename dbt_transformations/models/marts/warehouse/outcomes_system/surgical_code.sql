{{ config(alias='OUTCOMES_SYSTEM_SURGICAL_CODE') }}

WITH transform_data AS (
    SELECT  
        ID,
        BODYPARTID,
        SURGICALCODE,
        DESCRIPTION,
        ISACTIVE,
        CREATIONDATE,
        SURGICALRISKADJUSTMENTCATEGORYID
    FROM
    {{ ref('surgical_code_vw') }}
)

SELECT * FROM transform_data
