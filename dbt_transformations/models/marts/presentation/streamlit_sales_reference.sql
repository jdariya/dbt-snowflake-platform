{{ config(
    alias = 'STREAMLIT_SALES_REFERENCE',
    target_lag = '1 hour'
) }}

WITH region_clinic AS (
    SELECT
        'REGION_CLINIC' AS reference_type,
        region AS value_1,
        org_report_name AS value_2,
        NULL AS value_3,
        NULL AS value_4,
        NULL AS value_5,
        region || ' - ' || org_report_name AS display_name,
        active_status AS is_active
    FROM {{ ref('org_location_crosswalk') }}
    WHERE region IS NOT NULL
      AND org_report_name IS NOT NULL
      AND active_status = TRUE
),
 
provider AS (
    SELECT
        'PROVIDER' AS reference_type,
        CAST(npi AS VARCHAR) AS value_1,
        dh_last_name AS value_2,
        dh_first_name AS value_3,
        dh_credential AS value_4,
        dh_specialty AS value_5,
        dh_last_name || ', ' || dh_first_name || ' (' || npi || ')' AS display_name,
        TRUE AS is_active
    FROM {{ ref('provider_detail_for_pbi_sales_dashboard') }}
    WHERE dh_last_name IS NOT NULL
      AND dh_first_name IS NOT NULL
      AND npi IS NOT NULL
),
 
clinician AS (
    SELECT
        'CLINICIAN' AS reference_type,
        code AS value_1,
        last_name AS value_2,
        first_name AS value_3,
        category_code AS value_4,
        NULL AS value_5,
        last_name || ', ' || first_name || ' - ' || code || ' - ' || COALESCE(category_code, 'N/A') AS display_name,
        CASE
            WHEN effective_to_date IS NULL
              OR effective_to_date >= CURRENT_DATE()
            THEN TRUE
            ELSE FALSE
        END AS is_active
    FROM {{ ref('rtp_dm_provider') }}
    WHERE last_name IS NOT NULL
      AND first_name IS NOT NULL
      AND code IS NOT NULL
      AND (effective_to_date IS NULL OR effective_to_date >= CURRENT_DATE())
),
 
activity_type AS (
    SELECT
        'ACTIVITY_TYPE' AS reference_type,
        activity_type_name AS value_1,
        NULL AS value_2,
        NULL AS value_3,
        NULL AS value_4,
        NULL AS value_5,
        activity_type_name AS display_name,
        TRUE AS is_active
    FROM (
        SELECT 'CD Office Visit – Cold Call / Introduction' AS activity_type_name UNION ALL
        SELECT 'CD Office Visit – Follow Up with Materials' UNION ALL
        SELECT 'CD Office Visit – Scheduled Provider Meeting' UNION ALL
        SELECT 'CD Office Visit – Provider Shadow' UNION ALL
        SELECT 'CD Office Visit – Lunch (only)' UNION ALL
        SELECT 'CD Office Visit – In-service (only)' UNION ALL
        SELECT 'CD Office Visit – Lunch & Learn Session' UNION ALL
        SELECT 'CD Office Visit – School Screening' UNION ALL
        SELECT 'CD Office Visit – Check-in' UNION ALL
        SELECT 'CD Office Visit – Other' UNION ALL
        SELECT 'CD Interaction – Virtual In-Service' UNION ALL
        SELECT 'CD Interaction – In-Service at Clinic' UNION ALL
        SELECT 'CD Interaction – Clinic Tour' UNION ALL
        SELECT 'CD Interaction – Dinner / Other Event' UNION ALL
        SELECT 'CD Interaction – Community Event' UNION ALL
        SELECT 'CD Interaction – Conference / Symposium' UNION ALL
        SELECT 'CD Interaction – Phone Call' UNION ALL
        SELECT 'CD Interaction – Text' UNION ALL
        SELECT 'CD Interaction – Fax' UNION ALL
        SELECT 'CD Interaction – Email' UNION ALL
        SELECT 'CD Interaction – Other' UNION ALL
        SELECT 'CD Interaction – Outbound Referral'
    )
),
 
final AS (
    SELECT * FROM region_clinic
    UNION ALL
    SELECT * FROM provider
    UNION ALL
    SELECT * FROM clinician
    UNION ALL
    SELECT * FROM activity_type
)
 
SELECT *
FROM final