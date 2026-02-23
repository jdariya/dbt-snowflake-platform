{{ config(alias='OUTCOMES_SYSTEM_EPISODE_RECIPE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "EPISODERECIPE")}}
)

SELECT * FROM stage_data