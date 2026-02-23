{{ config(alias='OUTCOMES_SYSTEM_CHOICE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "CHOICE")}}
)

SELECT * FROM stage_data