{{ config(alias='WD_TIME_OFF_PLAN_BALANCE_POSITION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'TIME_OFF_PLAN_BALANCE_POSITION')}}
)

SELECT * FROM stage_data
