{{ config(alias='NICE_INTERACTION_HISTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('nice_interaction_history_vw') }}
)

SELECT 
    *
FROM
    stage_data
