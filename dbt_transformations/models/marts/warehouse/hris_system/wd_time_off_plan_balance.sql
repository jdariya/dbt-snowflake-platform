{{ config(alias='WD_TIME_OFF_PLAN_BALANCE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_time_off_plan_balance_vw') }}
)

SELECT 
    *
FROM
    stage_data
