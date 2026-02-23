{{ config(alias='RC_FORWARDING_NUMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_forwarding_number_vw') }}
)

SELECT 
    *
FROM
    stage_data
