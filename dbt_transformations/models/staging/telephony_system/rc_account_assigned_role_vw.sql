{{ config(alias='RC_ACCOUNT_ASSIGNED_ROLE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'ACCOUNT_ASSIGNED_ROLE')}}
)

SELECT * FROM stage_data
