{{ config(alias='RC_EXTENSION_DEVICE_MODEL_FEATURE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_device_model_feature_vw') }}
)

SELECT 
    *
FROM
    stage_data
