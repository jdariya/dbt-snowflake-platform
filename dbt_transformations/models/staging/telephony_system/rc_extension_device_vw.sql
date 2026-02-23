{{ config(alias='RC_EXTENSION_DEVICE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION_DEVICE')}}
)

SELECT * FROM stage_data
