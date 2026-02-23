{{ config(alias='RC_FORWARDING_NUMBER_FEATURE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_forwarding_number_feature_vw') }}
)

SELECT 
    *
FROM
    stage_data
