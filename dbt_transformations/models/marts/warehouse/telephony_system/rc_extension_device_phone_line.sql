{{ config(alias='RC_EXTENSION_DEVICE_PHONE_LINE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_device_phone_line_vw') }}
)

SELECT 
    *
FROM
    stage_data
