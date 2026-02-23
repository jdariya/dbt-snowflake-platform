{{ config(alias='NICE_SLA_SUMMARY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "SLA_SUMMARY")}}
)

SELECT * FROM stage_data