{{ config(alias='RC_MESSAGE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'MESSAGE')}}
)

SELECT * FROM stage_data
