{{ config(alias='RC_EXTENSION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_extension_vw') }}
)

SELECT 
    *
FROM
    stage_data
