{{ config(alias='CLINICAL_FTE_BUDGET_JOB_FAMILY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('clinical_fte_budget_job_family_vw') }}
)

SELECT * FROM stage_data
