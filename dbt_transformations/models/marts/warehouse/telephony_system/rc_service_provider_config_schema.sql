{{ config(alias='RC_SERVICE_PROVIDER_CONFIG_SCHEMA') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_service_provider_config_schema_vw') }}
)

SELECT 
    *
FROM
    stage_data
