{{ config(alias='OUTCOMES_SYSTEM_NON_PARTICIPATION_REASON') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "NONPARTICIPATIONREASON")}}
)

SELECT * FROM stage_data