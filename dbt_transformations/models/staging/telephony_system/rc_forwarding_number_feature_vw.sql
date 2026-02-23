{{ config(alias='RC_FORWARDING_NUMBER_FEATURE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'FORWARDING_NUMBER_FEATURE')}}
)

SELECT * FROM stage_data
