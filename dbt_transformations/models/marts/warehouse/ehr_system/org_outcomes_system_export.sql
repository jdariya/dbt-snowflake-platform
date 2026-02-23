WITH org_outcomes_system_export AS (
    SELECT
        *
    FROM
       {{ ref('org_outcomes_system_export_vw') }}
)


SELECT 
    *
FROM
    org_outcomes_system_export
