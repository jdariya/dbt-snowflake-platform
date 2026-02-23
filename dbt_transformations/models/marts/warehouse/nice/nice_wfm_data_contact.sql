{{ config(alias='NICE_WFM_DATA_CONTACT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_wfm_data_contact_vw') }}
)

SELECT 
    *
FROM
    stage_data
