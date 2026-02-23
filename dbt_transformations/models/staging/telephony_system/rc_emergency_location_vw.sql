{{ config(alias='RC_EMERGENCY_LOCATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EMERGENCY_LOCATION')}}
)

SELECT * FROM stage_data
