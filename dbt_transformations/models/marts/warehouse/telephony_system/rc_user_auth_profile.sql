{{ config(alias='RC_USER_AUTH_PROFILE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_auth_profile_vw') }}
)

SELECT 
    *
FROM
    stage_data
