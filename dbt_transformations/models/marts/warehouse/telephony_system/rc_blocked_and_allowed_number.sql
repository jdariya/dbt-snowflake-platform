{{ config(alias='RC_BLOCKED_AND_ALLOWED_NUMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_blocked_and_allowed_number_vw') }}
)

SELECT 
    *
FROM
    stage_data
