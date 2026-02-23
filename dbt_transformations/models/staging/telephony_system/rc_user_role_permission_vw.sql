{{ config(alias='RC_USER_ROLE_PERMISSION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_ROLE_PERMISSION')}}
)

SELECT * FROM stage_data
