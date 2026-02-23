{{ config(alias='NICE_CAMPAIGN') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_campaign_vw') }}
)

SELECT 
    *
FROM
    stage_data
