{{ config(alias='WD_TIME_OFF_PLAN_BALANCE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'TIME_OFF_PLAN_BALANCE')}}
)

SELECT * FROM stage_data
