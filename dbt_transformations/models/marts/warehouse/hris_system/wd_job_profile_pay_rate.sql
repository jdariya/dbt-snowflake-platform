{{ config(alias='WD_JOB_PROFILE_PAY_RATE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_job_profile_pay_rate_vw') }}
)

SELECT 
    *
FROM
    stage_data
