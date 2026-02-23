{{ config(alias='NICE_SKILL_CALL_DATA') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "SKILL_CALL_DATA")}}
)

SELECT * FROM stage_data