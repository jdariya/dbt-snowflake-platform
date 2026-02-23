{{ config(alias='RC_EMERGENCY_LOCATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_emergency_location_vw') }}
)

SELECT 
    *
FROM
    stage_data
