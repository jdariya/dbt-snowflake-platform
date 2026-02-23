{{ config(alias='RC_USER_FEATURE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_feature_vw') }}
)

SELECT 
    *
FROM
    stage_data
