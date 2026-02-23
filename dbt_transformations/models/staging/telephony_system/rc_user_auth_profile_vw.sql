{{ config(alias='RC_USER_AUTH_PROFILE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_AUTH_PROFILE')}}
)

SELECT * FROM stage_data
