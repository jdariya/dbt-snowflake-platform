{{ config(alias='RC_USER_AUTH_PROFILE_SCOPE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_AUTH_PROFILE_SCOPE')}}
)

SELECT * FROM stage_data
