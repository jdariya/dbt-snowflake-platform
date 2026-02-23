{{ config(alias='RC_USER_PERMISSION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_PERMISSION')}}
)

SELECT * FROM stage_data
