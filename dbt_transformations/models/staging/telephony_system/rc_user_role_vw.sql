{{ config(alias='RC_USER_ROLE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_ROLE')}}
)

SELECT * FROM stage_data
