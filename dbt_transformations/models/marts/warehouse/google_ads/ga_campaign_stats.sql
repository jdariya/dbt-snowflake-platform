{{ config(alias='GA_CAMPAIGN_STATS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('ga_campaign_stats_vw') }}
)

SELECT 
    *
FROM
    stage_data
