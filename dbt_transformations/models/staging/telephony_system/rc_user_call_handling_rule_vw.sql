{{ config(alias='RC_USER_CALL_HANDLING_RULE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_CALL_HANDLING_RULE')}}
)

SELECT * FROM stage_data
