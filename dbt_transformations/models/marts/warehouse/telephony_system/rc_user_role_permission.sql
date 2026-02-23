{{ config(alias='RC_USER_ROLE_PERMISSION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_role_permission_vw') }}
)

SELECT 
    *
FROM
    stage_data
