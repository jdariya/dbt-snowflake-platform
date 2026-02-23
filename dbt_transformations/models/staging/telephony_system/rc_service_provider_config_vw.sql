{{ config(alias='RC_SERVICE_PROVIDER_CONFIG') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'SERVICE_PROVIDER_CONFIG')}}
)

SELECT * FROM stage_data
