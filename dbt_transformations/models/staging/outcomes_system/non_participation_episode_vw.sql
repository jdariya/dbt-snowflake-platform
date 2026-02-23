{{ config(alias='OUTCOMES_SYSTEM_NON_PARTICIPATION_EPISODE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "NONPARTICIPATIONEPISODE")}}
)

SELECT * FROM stage_data