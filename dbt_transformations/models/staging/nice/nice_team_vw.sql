{{ config(alias='NICE_TEAM') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "TEAM")}}
)

SELECT * FROM stage_data