
{{ config(alias='PEC_SUMMARY_REPORT_PR_VW') }}

WITH summary_report_stage_data AS (
    SELECT
        *
    FROM
        {{ref('summary_report_vw')}}
)

SELECT * FROM summary_report_stage_data
