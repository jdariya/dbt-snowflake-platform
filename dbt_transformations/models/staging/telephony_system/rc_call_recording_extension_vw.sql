{{ config(alias='RC_CALL_RECORDING_EXTENSION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CALL_RECORDING_EXTENSION')}}
)

SELECT * FROM stage_data
