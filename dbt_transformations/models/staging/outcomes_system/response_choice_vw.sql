{{ config(alias='OUTCOMES_SYSTEM_RESPONSE_CHOICE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "RESPONSECHOICE")}}
)

SELECT * FROM stage_data