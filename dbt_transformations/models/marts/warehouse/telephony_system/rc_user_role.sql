{{ config(alias='RC_USER_ROLE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_role_vw') }}
)

SELECT 
    *
FROM
    stage_data
