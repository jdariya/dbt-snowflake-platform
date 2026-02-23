{{ config(alias='RC_INCLUDED_PERMISSION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_included_permission_vw') }}
)

SELECT 
    *
FROM
    stage_data
