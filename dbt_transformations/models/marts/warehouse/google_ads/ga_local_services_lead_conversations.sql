{{ config(alias='GA_LOCAL_SERVICES_LEAD_CONVERSATIONS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('ga_local_services_lead_conversations_vw') }}
)

SELECT 
    *
FROM
    stage_data
