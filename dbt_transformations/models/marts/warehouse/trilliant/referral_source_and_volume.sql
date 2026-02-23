{{ config(alias='REFERRAL_SOURCE_AND_VOLUME') }}

WITH main AS (
    SELECT 
      referring_provider_name,
      referring_provider_primary_organization_name,
      COALESCE(NULLIF(site_of_service_cbsa_name, ''), NULL)      AS geo_bucket,
      COALESCE(NULLIF(visit_service_line, ''), NULLIF(service_line, ''), 'Unknown') AS service_line,
      visit_id
    FROM        
        {{ ref('visits_pt_vw') }}
    WHERE referring_provider_npi IS NOT NULL
)

SELECT
    geo_bucket,
    referring_provider_name,
    referring_provider_primary_organization_name,
    service_line,
    COUNT(DISTINCT visit_id) AS referral_cnt
FROM main
GROUP BY 1,2,3,4
ORDER BY geo_bucket, referral_cnt DESC