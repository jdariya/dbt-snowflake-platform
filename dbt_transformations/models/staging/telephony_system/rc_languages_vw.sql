{{ config(alias='RC_LANGUAGES') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'LANGUAGES')}}
)

SELECT * FROM stage_data
