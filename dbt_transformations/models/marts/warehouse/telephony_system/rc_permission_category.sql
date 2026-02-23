{{ config(alias='RC_PERMISSION_CATEGORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_permission_category_vw') }}
)

SELECT 
    *
FROM
    stage_data
