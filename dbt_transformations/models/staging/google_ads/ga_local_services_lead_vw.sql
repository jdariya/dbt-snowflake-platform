{{ config(alias='GA_LOCAL_SERVICES_LEAD') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('GOOGLE_ADS', 'LOCAL_SERVICES_LEAD')}}
)

SELECT * FROM stage_data
