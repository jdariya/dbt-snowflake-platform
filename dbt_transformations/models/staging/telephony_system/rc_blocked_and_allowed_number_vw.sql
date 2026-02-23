{{ config(alias='RC_BLOCKED_AND_ALLOWED_NUMBER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'BLOCKED_AND_ALLOWED_NUMBER')}}
)

SELECT * FROM stage_data
