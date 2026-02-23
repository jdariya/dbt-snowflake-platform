{{ config(alias='RC_CALL_RECORDING_SETTING') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALL_RECORDING_SETTING')}}
)

SELECT * FROM stage_data
