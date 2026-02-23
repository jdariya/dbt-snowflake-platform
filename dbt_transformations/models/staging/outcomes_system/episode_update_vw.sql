{{ config(alias='OUTCOMES_SYSTEM_EPISODE_UPDATE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "EPISODEUPDATE")}}
)

SELECT * FROM stage_data