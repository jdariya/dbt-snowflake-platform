{{ config(alias='RC_USER_TEMPLATE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_TEMPLATE')}}
)

SELECT * FROM stage_data
