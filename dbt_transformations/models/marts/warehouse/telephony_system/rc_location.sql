{{ config(alias='RC_LOCATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_location_vw') }}
)

SELECT 
    *
FROM
    stage_data
