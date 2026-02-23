{{ config(alias='RC_ACCOUNT_ASSIGNED_ROLE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_account_assigned_role_vw') }}
)

SELECT 
    *
FROM
    stage_data
