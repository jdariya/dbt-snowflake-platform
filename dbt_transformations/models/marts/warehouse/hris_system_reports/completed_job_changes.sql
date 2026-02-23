{{ config(alias='COMPLETED_JOB_CHANGES') }}

WITH stage_data AS (
    SELECT
        BUSINESS_PROCESS_REASON,
        BUSINESS_PROCESS_TYPE,
        CLINIC,
        LEFT(CLINIC, 4) AS CLINIC_ID,
        DISCIPLINE,
        EFFECTIVE,
        JOB_FAMILY,
        JOB_FAMILY_GROUP,
        JOB_PROFILE,
        NEW_FTE,
        OLD_FTE,
        REGION,
        TEAMMATE_ID,
        TERRITORY,
        TRANSACTION_STATUS,
        WORKER,
        _FIVETRAN_DELETED,
        _FIVETRAN_ID,
        _FIVETRAN_SYNCED
    FROM
    {{ ref('completed_job_changes_vw') }}
)

SELECT * FROM stage_data
