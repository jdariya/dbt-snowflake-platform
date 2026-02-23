{{ config(alias='RC_ACCOUNT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'ACCOUNT')}}
)

SELECT * FROM stage_data
