{{ config(alias='WD_SCORECARD') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'SCORECARD')}}
)

SELECT * FROM stage_data
