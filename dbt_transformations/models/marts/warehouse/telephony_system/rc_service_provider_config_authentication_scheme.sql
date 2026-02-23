{{ config(alias='RC_SERVICE_PROVIDER_CONFIG_AUTHENTICATION_SCHEME') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_service_provider_config_authentication_scheme_vw') }}
)

SELECT 
    *
FROM
    stage_data
