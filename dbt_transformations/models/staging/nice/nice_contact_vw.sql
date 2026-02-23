{{ config(alias='NICE_CONTACT') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "CONTACT")}}
)

SELECT * FROM stage_data