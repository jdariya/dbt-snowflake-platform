{{ config(alias='NICE_AGENT') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "AGENT")}}
)

SELECT * FROM stage_data