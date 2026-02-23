{{ config(alias='CLINIC_MASTER') }}

WITH transform_data AS (
    SELECT  
        DATE_CREATED,
        ADP_CODE,
        EHR_SYSTEM_CODE,
        EHR_SYSTEM_NAME,
        CLINIC_NAME,
        COHORT,
        GP_SEGMENT_THREE
    FROM
    {{ ref('clinic_master_vw') }}
)

SELECT * FROM transform_data
