{{ config(alias='GA_LEAD_FORM_SUBMISSION_DATA') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('GOOGLE_ADS', 'LEAD_FORM_SUBMISSION_DATA')}}
)

SELECT * FROM stage_data
