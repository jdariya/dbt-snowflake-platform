{{ config(alias='RC_EXTENSION_DEVICE_MODEL_ADD_ON') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION_DEVICE_MODEL_ADD_ON')}}
)

SELECT * FROM stage_data
