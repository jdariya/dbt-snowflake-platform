{{ config(alias='NICE_SKILL_DISPOSITION') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "SKILL_DISPOSITION")}}
)

SELECT * FROM stage_data