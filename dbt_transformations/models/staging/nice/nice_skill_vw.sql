{{ config(alias='NICE_SKILL') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "SKILL")}}
)

SELECT * FROM stage_data