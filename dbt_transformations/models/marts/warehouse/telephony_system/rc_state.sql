{{ config(alias='RC_STATE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_state_vw') }}
)

SELECT 
    *
FROM
    stage_data
