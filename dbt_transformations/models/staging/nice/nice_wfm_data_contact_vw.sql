{{ config(alias='NICE_WFM_DATA_CONTACT') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "WFM_DATA_CONTACT")}}
)

SELECT * FROM stage_data