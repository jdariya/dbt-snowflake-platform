{{ config(alias='GA_LOCAL_SERVICES_LEAD_CONVERSATIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('GOOGLE_ADS', 'LOCAL_SERVICES_LEAD_CONVERSATIONS')}}
)

SELECT * FROM stage_data
