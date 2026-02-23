{{ config(alias='RC_USER_AUTH_PROFILE_SCOPE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_auth_profile_scope_vw') }}
)

SELECT 
    *
FROM
    stage_data
