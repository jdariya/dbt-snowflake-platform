{{ config(alias='RC_COUNTRY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'COUNTRY')}}
)

SELECT * FROM stage_data
