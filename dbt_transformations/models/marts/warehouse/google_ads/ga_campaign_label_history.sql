{{ config(alias='GA_CAMPAIGN_LABEL_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('ga_campaign_label_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
