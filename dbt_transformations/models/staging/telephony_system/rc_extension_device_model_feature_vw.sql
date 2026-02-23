{{ config(alias='RC_EXTENSION_DEVICE_MODEL_FEATURE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION_DEVICE_MODEL_FEATURE')}}
)

SELECT * FROM stage_data
