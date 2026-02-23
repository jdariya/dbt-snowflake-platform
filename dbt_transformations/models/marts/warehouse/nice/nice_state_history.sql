{{ config(alias='NICE_STATE_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_state_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
