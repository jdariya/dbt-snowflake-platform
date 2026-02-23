{{ config(alias='OUTCOMES_SYSTEM_DROP_DOWN') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "DROPDOWN")}}
)

SELECT * FROM stage_data