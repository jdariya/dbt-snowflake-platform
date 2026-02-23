{{ config(alias='RC_EXTENSION_DEVICE_PHONE_LINE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION_DEVICE_PHONE_LINE')}}
)

SELECT * FROM stage_data
