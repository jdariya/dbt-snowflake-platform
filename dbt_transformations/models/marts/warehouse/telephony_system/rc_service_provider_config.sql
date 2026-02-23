{{ config(alias='RC_SERVICE_PROVIDER_CONFIG') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_service_provider_config_vw') }}
)

SELECT 
    *
FROM
    stage_data
