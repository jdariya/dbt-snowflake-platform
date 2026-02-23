{{ config(alias='RC_EXTENSION_DEVICE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_device_vw') }}
)

SELECT 
    *
FROM
    stage_data
