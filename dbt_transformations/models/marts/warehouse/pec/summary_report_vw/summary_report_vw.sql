
{{ config(alias='PEC_SUMMARY_REPORT_VW') }}

WITH summary_report_stage_data AS (
    SELECT
        *
    FROM
       {{ ref('summary_report') }}
)

SELECT * FROM summary_report_stage_data
