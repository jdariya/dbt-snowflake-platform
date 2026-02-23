{{ config(alias='GA_LEAD_FORM_SUBMISSION_DATA') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('ga_lead_form_submission_data_vw') }}
)

SELECT 
    *
FROM
    stage_data
