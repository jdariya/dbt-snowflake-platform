{{ config(alias='NICE_CAMPAIGN') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "CAMPAIGN")}}
)

SELECT * FROM stage_data