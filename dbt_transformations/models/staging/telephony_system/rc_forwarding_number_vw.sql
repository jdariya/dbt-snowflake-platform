{{ config(alias='RC_FORWARDING_NUMBER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'FORWARDING_NUMBER')}}
)

SELECT * FROM stage_data
