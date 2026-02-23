{{ config(alias='RC_SERVICE_PROVIDER_CONFIG_SCHEMA') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'SERVICE_PROVIDER_CONFIG_SCHEMA')}}
)

SELECT * FROM stage_data
