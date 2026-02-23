{{ config(alias='GA_CAMPAIGN_LABEL_HISTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('GOOGLE_ADS', 'CAMPAIGN_LABEL_HISTORY')}}
)

SELECT * FROM stage_data
