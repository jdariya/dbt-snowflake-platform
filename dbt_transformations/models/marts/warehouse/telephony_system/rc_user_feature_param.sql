{{ config(alias='RC_USER_FEATURE_PARAM') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_feature_param_vw') }}
)

SELECT 
    *
FROM
    stage_data
