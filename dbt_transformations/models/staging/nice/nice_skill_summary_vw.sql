{{ config(alias='NICE_SKILL_SUMMARY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "SKILL_SUMMARY")}}
)

SELECT * FROM stage_data