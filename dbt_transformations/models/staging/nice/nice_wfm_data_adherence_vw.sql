{{ config(alias='NICE_WFM_DATA_ADHERENCE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "WFM_DATA_ADHERENCE")}}
)

SELECT * FROM stage_data