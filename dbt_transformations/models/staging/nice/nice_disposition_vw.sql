{{ config(alias='NICE_DISPOSITION') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "DISPOSITION")}}
)

SELECT * FROM stage_data