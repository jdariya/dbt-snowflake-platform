{{ config(alias='RC_EXTENSION_GRANT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_grant_vw') }}
)

SELECT 
    *
FROM
    stage_data
