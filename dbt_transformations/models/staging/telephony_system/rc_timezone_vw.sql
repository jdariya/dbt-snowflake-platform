{{ config(alias='RC_TIMEZONE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'TIMEZONE')}}
)

SELECT * FROM stage_data
