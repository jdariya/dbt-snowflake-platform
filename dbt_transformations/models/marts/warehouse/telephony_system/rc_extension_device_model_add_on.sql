{{ config(alias='RC_EXTENSION_DEVICE_MODEL_ADD_ON') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_device_model_add_on_vw') }}
)

SELECT 
    *
FROM
    stage_data
