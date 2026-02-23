{{ config(alias='RC_USER_TEMPLATE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_template_vw') }}
)

SELECT 
    *
FROM
    stage_data
