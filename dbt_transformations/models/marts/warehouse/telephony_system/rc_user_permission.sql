{{ config(alias='RC_USER_PERMISSION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_permission_vw') }}
)

SELECT 
    *
FROM
    stage_data
