{{ config(alias='NICE_STATE_HISTORY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('NICE', "STATE_HISTORY")}}
)

SELECT * FROM stage_data