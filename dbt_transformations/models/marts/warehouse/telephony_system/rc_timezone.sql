{{ config(alias='RC_TIMEZONE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_timezone_vw') }}
)

SELECT 
    *
FROM
    stage_data
