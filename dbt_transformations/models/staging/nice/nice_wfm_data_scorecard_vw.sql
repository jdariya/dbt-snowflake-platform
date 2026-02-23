{{ config(alias='NICE_WFM_DATA_SCORECARD') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "WFM_DATA_SCORECARD")}}
)

SELECT * FROM stage_data