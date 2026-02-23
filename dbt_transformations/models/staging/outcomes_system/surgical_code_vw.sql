{{ config(alias='OUTCOMES_SYSTEM_SURGICAL_CODE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "SURGICALCODE")}}
)

SELECT * FROM stage_data