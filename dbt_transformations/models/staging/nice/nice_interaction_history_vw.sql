{{ config(alias='NICE_INTERACTION_HISTORY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "INTERACTION_HISTORY")}}
)

SELECT * FROM stage_data