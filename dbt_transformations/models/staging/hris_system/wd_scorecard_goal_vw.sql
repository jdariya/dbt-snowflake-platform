{{ config(alias='WD_SCORECARD_GOAL') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'SCORECARD_GOAL')}}
)

SELECT * FROM stage_data
