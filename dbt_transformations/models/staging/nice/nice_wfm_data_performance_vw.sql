{{ config(alias='NICE_WFM_DATA_PERFORMANCE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "WFM_DATA_PERFORMANCE")}}
)

SELECT * FROM stage_data